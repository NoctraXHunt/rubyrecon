source "https://rubygems.org"

ruby ">= 2.7.0"

# Metadata
name "ruby-recon-ultra"
version "1.0.0"
summary "Complete Security Assessment Framework"
description "Professional reconnaissance and vulnerability scanning tool"
authors ["XNoctra"]
email ["contact@example.com"]
homepage "https://github.com/XNoctra/ruby-recon-ultra"
license "MIT"

# Main dependencies (already included in Ruby stdlib)
# These are listed for documentation purposes
# require 'socket'
# require 'timeout'
# require 'net/http'
# require 'uri'
# require 'json'
# require 'openssl'
# require 'resolv'
# require 'thread'
# require 'zlib'
# require 'base64'
# require 'ipaddr'
# require 'open3'
# require 'csv'
# require 'digest'
# require 'securerandom'
# require 'cgi'
# require 'fileutils'
# require 'readline'

# Optional dependencies for enhanced features (uncomment if needed)
# gem "nokogiri", "~> 1.15", ">= 1.15.4"  # For HTML parsing
# gem "mechanize", "~> 2.9"                # For web automation
# gem "colorize", "~> 1.1"                 # For enhanced colors
# gem "progress_bar", "~> 1.3"             # For better progress bars
# gem "terminal-table", "~> 3.0"           # For table output

# Development dependencies
group :development do
  gem "rake", "~> 13.0"
  gem "minitest", "~> 5.0"
  gem "rubocop", "~> 1.50"
end

# Platform specific
platforms :linux, :darwin do
  # Linux/macOS specific gems if needed
end

platform :mswin, :mingw, :x64_mingw do
  # Windows specific gems if needed
  gem "win32api", "~> 0.1.0"
end
