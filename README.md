# Ruby Recon

<p align="center">
  <img src="https://img.shields.io/badge/Category-Offensive%20Security-4b0082?style=for-the-badge">
  <img src="https://img.shields.io/badge/Language-Ruby-8b0000?style=for-the-badge">
  <img src="https://img.shields.io/badge/Version-1.0-111111?style=for-the-badge">
  <img src="https://img.shields.io/badge/Platform-Linux%20%7C%20Termux-006400?style=for-the-badge">
</p>

<p align="center">
  <b>Ruby Recon</b><br>
  <i>Professional reconnaissance & vulnerability assessment framework</i><br>
  <i>Built for authorized penetration testing, CTFs, and security research</i>
</p>

---

## Overview

**Ruby Recon** is a modular offensive security framework written in Ruby,  
designed to perform **early-stage penetration testing activities** with clarity and precision.

The framework focuses on:
- Attack surface discovery
- Asset and endpoint enumeration
- Input point analysis
- Initial vulnerability validation

It is intentionally lightweight, readable, and extensible —  
prioritizing **signal over noise**.

---

## Features

### Reconnaissance
- Network port scanning
- Basic service identification

### SQL Injection Detection
- Error-based SQLi testing
- Parameter behavior analysis
- Controlled payload validation

### Cross-Site Scripting (XSS)
- Reflected XSS detection
- Input reflection analysis

### Subdomain Enumeration
- Wordlist-based discovery
- DNS resolution verification

### Directory & File Enumeration
- Hidden endpoint discovery
- Common file exposure checks

### Reporting
- TXT
- JSON
- HTML  
Structured, evidence-ready reports.

### Interface
- Dark-themed CLI
- Status-based indicators
- Clean, professional output

---

## Supported Platforms

- Termux (Android)
- Debian / Ubuntu
- Kali Linux
- Arch Linux
- Generic Linux distributions

**Ruby 2.7+ recommended**

---

## Installation

### Termux

```bash
pkg update && pkg upgrade -y
pkg install ruby git -y
gem install json openssl net-http uri resolv

git clone https://github.com/yourusername/ruby-recon-ultra.git
cd ruby-recon-ultra
ruby scan.rb
```

---

### Debian / Ubuntu / Kali Linux

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install ruby git -y
gem install json openssl net-http uri resolv

git clone https://github.com/yourusername/ruby-recon-ultra.git
cd ruby-recon-ultra
ruby scan.rb
```

---

### Arch Linux

```bash
sudo pacman -Syu ruby git --noconfirm
gem install json openssl net-http uri resolv

git clone https://github.com/yourusername/ruby-recon-ultra.git
cd ruby-recon-ultra
ruby scan.rb
```

---

## Usage

```bash
ruby scan.rb
```

Optional system-wide installation:

```bash
chmod +x scan.rb
sudo cp scan.rb /usr/local/bin/ruby-recon
ruby-recon
```

---

## Modules

```
1. Full Security Assessment
2. Network Reconnaissance
3. SQL Injection Scan
4. XSS Scan
5. Subdomain Enumeration
6. Directory Enumeration
7. Quick Scan
8. About
9. Exit
```

---

## CLI Text Animation

Ruby Recon Ultra uses **subtle typing-style text animation**  
to improve execution flow and readability without visual clutter.

### Example Runtime Output

```
Initializing framework...
Loading reconnaissance modules...
Preparing payload engine...
Analyzing target surface...
Scan in progress...
```

Animation behavior:
- Minimal delay
- No ASCII banners
- No flashing effects
- Professional, focused feedback

---

## Roadmap

### v1.0 — Foundation (Current)
- Core recon modules
- SQL Injection detection (error-based)
- Reflected XSS detection
- Subdomain & directory enumeration
- Multi-format reporting

### v1.1 — Stability & Performance
- Improved request handling
- Better timeout and retry logic
- Modular payload loading
- Logging improvements

### v2.0 — Advanced Capabilities
- Threaded scanning engine
- Blind SQL Injection (time-based)
- Stored XSS detection
- Custom payload engine
- Plugin-based architecture

### v2.5 — Stealth Mode
- Request randomization
- User-Agent rotation
- Delay and jitter control
- Reduced scan fingerprinting

### v3.0 — Framework Tier
- Workspace-based projects
- Target history comparison
- Executive-ready HTML reports
- CI/CD friendly execution mode

---

## Legal Notice

This framework is intended **STRICTLY for authorized security testing**.

You must:
- Own the target system, or
- Have explicit permission to test it

Unauthorized usage is illegal and unethical.

**The developer assumes no responsibility for misuse.**

---

## Author

**XNoctra**  
Offensive Security • CTF • Research  

Community: https://t.me/Atlas4Sec

---

## License

Educational and research use only.  
No warranty. No liability.

**Use responsibly.**
