# 만들어진 사이트를 공개하기 전에 검사한다. 추가 설치 없이 macOS의 ruby로 실행된다.
#   ruby _tools/check.rb [만든 폴더, 기본값 _site]
require 'yaml'
require 'set'
require 'cgi'
Encoding.default_external = 'UTF-8'
Dir.chdir(File.expand_path('..', __dir__))
OUT = File.expand_path(ARGV[0] || '_site')
ERRORS = []
def fail!(message)
  ERRORS << message
  nil
end
abort "만든 사이트가 없습니다: #{OUT}" unless File.exist?("#{OUT}/index.html")

config = YAML.load_file('_config.yml')
languages = YAML.load_file('_data/languages.yml').map { |l| l['code'] }
apps = YAML.load_file('_data/apps.yml')
legacy = YAML.load_file('_data/legacy.yml')
site = config['url']

# 주소를 만든 파일 경로로 바꾼다.
def file_for(path)
  path = CGI.unescape(path)
  File.join(OUT, path.end_with?('/') ? "#{path}index.html" : path)
end

# 1. 번역: 언어마다 공통 문구의 항목이 같고, 앱마다 모든 페이지가 있어야 한다.
def keys(value, path = '')
  case value
  when Hash then value.flat_map { |k, v| keys(v, "#{path}/#{k}") }
  when Array then ["#{path}(#{value.size}개)"]
  else [value.to_s.strip.empty? ? "#{path}(비어 있음)" : path]
  end
end
texts = languages.map do |code|
  file = "_data/text/#{code}.yml"
  next fail!("공통 문구 파일이 없음: #{file}") unless File.exist?(file)
  [code, YAML.load_file(file)]
end.compact.to_h
# 이 앱의 페이지가 있는 언어
page_languages = ->(app) { app && app['page_languages'] || languages }
all_keys = texts.values.flat_map { |t| keys(t) }.uniq
texts.each do |code, text|
  absent = apps.reject { |app| page_languages[app].include?(code) }.map { |app| "/apps/#{app['id']}/" }
  (all_keys - keys(text)).reject { |key| key.start_with?(*absent) }.each { |key| fail!("_data/text/#{code}.yml에 없거나 개수가 다름: #{key}") }
  keys(text).grep(/비어/).each { |key| fail!("_data/text/#{code}.yml: #{key}") }
  (languages - text['stores'].keys).each { |c| fail!("_data/text/#{code}.yml stores에 #{c} 없음") }
  apps.each do |app|
    next unless page_languages[app].include?(code)
    copy = text['apps'][app['id']] or next fail!("_data/text/#{code}.yml에 앱 문구 없음: #{app['id']}")
    fail!("#{code} #{app['id']}: 스크린샷 설명과 사진 수가 다름") if copy['shots'].to_a.size != (app['shots'].is_a?(Hash) ? app['shots'][code] : app['shots']).to_a.size
    expected = (app['hidden'] ? [] : ['index']) + app['pages']
    expected.each { |page| fail!("본문 파일이 없음: #{code}/#{app['id']}/#{page}.html") unless File.exist?("#{code}/#{app['id']}/#{page}.html") }
  end
  fail!("첫 화면 파일이 없음: #{code}/index.html") unless File.exist?("#{code}/index.html")
end
apps.reject { |app| app['hidden'] || !app['store'] }.each { |app| fail!("#{app['id']}: store_default의 스토어가 없음") unless app['store'][app['store_default']] }

# 2. 만들어진 모든 페이지: 링크, 앵커, 태그 짝과 언어 연결
documents = Dir["#{OUT}/**/*.html"].map { |f| ['/' + f.delete_prefix("#{OUT}/").sub(/index\.html\z/, ''), File.read(f)] }.to_h
ids = documents.transform_values { |html| html.scan(/\sid="([^"]*)"/).flatten }
VOID = %w[meta link img br hr input].to_set
documents.each do |path, html|
  ids[path].group_by(&:itself).each { |id, same| fail!("#{path}: id 중복 ##{id}") if same.size > 1 }
  fail!("#{path}: 처리되지 않은 템플릿") if html =~ /\{\{|\{%|Liquid (error|syntax)/
  stack = []
  html.gsub(/<!--.*?-->/m, '').gsub(%r{(<(script|style)\b[^>]*>).*?</\2>}m, '\1</\2>').scan(%r{<(/?)([a-zA-Z][\w-]*)\b[^>]*?(/?)>}) do |close, tag, self_close|
    tag = tag.downcase
    next if VOID.include?(tag) || self_close == '/'
    if close == '' then stack << tag
    elsif stack.pop != tag then fail!("#{path}: 태그 짝이 맞지 않음 </#{tag}>"); break
    end
  end
  fail!("#{path}: 닫지 않은 태그 #{stack.join(' ')}") unless stack.empty?
  html.scan(/<img\b[^>]*>/).each { |img| fail!("#{path}: alt 없는 그림") unless img.include?('alt="') }
  html.scan(/\s(?:href|src)="([^"]*)"/).flatten.map { |u| CGI.unescapeHTML(u) }.each do |url|
    next if url.start_with?('mailto:', 'data:')
    url = url.delete_prefix(site)
    next if url.start_with?('https://')
    next fail!("#{path}: 허용하지 않는 주소 #{url}") if url.start_with?('http:', '//')
    target, anchor = url.split('#', 2)
    target = path if target.empty?
    next fail!("#{path}: /로 시작하지 않는 주소 #{url}") unless target.start_with?('/')
    next fail!("#{path}: 없는 주소 #{url}") unless File.file?(file_for(target))
    fail!("#{path}: 없는 위치 #{url}") if anchor && !(ids[target] || []).include?(anchor)
  end
  fail!("#{path}: 외부 스크립트나 스타일") if html =~ /<(script|link rel="stylesheet")[^>]*(src|href)="https?:/

  code = path.split('/')[1]
  next if !languages.include?(code) || legacy['pages'].key?(path)
  app = apps.find { |a| a['id'] == path.split('/')[2] }
  available = page_languages[app]
  fail!("#{path}: lang이 #{code}가 아님") unless html.include?(%(<html lang="#{code}">))
  menu = html[/<nav class="languages".*?<\/nav>/m].to_s.scan(/href="([^"]*)" lang="([^"]*)"/)
  fail!("#{path}: 언어 메뉴가 빠짐") unless menu.map(&:last) == languages & available
  noindex = html.include?('name="robots" content="noindex"')
  if app && app['hidden']
    fail!("#{path}: 숨긴 앱인데 noindex가 없음") unless noindex
  elsif noindex then next
  end
  fail!("#{path}: canonical이 다름") unless html.include?(%(rel="canonical" href="#{site}#{path}"))
  alternates = html.scan(/hreflang="([^"]*)" href="([^"]*)"/).to_h
  (alternates.keys - available - ['x-default']).each { |other| fail!("#{path}: 없는 언어 #{other}로 연결됨") }
  available.each do |other|
    same = path.sub("/#{code}/", "/#{other}/")
    fail!("#{path}: #{other} 번역 페이지가 없음") unless documents[same]
    fail!("#{path}: hreflang #{other}가 빠짐") unless alternates[other] == site + same
    fail!("#{path}: 언어 메뉴 #{other}가 같은 페이지로 가지 않음") unless menu.include?([same, other])
  end
  fail!("#{path}: x-default가 빠짐") unless alternates['x-default']
end

# 첫 화면에는 앱 소개만 연결하므로, 나머지 페이지는 모두 앱 소개에서 열려야 한다.
languages.product(apps).each do |code, app|
  next unless page_languages[app].include?(code)
  home = "/#{code}/#{app['id']}/"
  body = ->(path) { documents[path].to_s[/<main.*<\/main>/m].to_s }
  # 숨긴 앱은 자기 페이지가 아닌 어디에서도 연결하지 않아야 한다.
  if app['hidden']
    documents.each { |path, html| fail!("#{path}: 숨긴 앱 #{app['id']}로 연결됨") if !path.include?("/#{app['id']}/") && html.include?(%(href="#{home})) }
    next
  end
  count = body["/#{code}/"].scan(%(href="#{home}")).size
  fail!("/#{code}/: #{home} 링크가 #{count}개") unless count == 1
  app['pages'].each { |page| fail!("#{home}: #{page} 링크가 빠짐") unless body[home].include?(%(href="#{home}#{page}/")) }
end

# 3. 예전 주소: 스크립트, meta 이동과 링크가 모두 같은 새 주소를 가리켜야 한다.
legacy['pages'].each do |old, target|
  html = documents[old] or next fail!("예전 주소가 열리지 않음: #{old}")
  if target.start_with?('choose')
    rest = target.split(' ')[1].to_s
    languages.each { |c| fail!("#{old}: #{c} 링크가 없음") unless html.include?(%(<a href="/#{c}/#{rest}")) }
    fail!("#{old}: 자동 이동 주소가 다름") unless html.include?("'/' + code + '/#{rest}'")
  else
    fail!("#{old}: 스크립트 이동이 다름") unless html.include?(%(location.replace("#{target}" + location.search + location.hash)))
    fail!("#{old}: meta 이동이 다름") unless html.include?(%(<noscript><meta http-equiv="refresh" content="0; url=#{target}"></noscript>))
    fail!("#{old}: 링크가 다름") unless html.include?(%(<a href="#{target}"))
    fail!("#{old}: 새 주소가 없음 #{target}") unless documents[target]
  end
end
legacy['files'].each { |file| fail!("예전 파일이 열리지 않음: #{file}") unless File.file?(file_for(file)) }

puts "페이지 #{documents.size}개, 예전 주소 #{legacy['pages'].size}개, 예전 파일 #{legacy['files'].size}개 검사"
if ERRORS.empty? then puts '문제 없음'
else puts ERRORS.uniq, "문제 #{ERRORS.uniq.size}개"; exit 1
end
