#!/bin/bash
set -e
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
print_ok() { echo -e "${GREEN}[✓]${NC} $1"; }
print_err() { echo -e "${RED}[✗]${NC} $1"; }
print_info() { echo -e "${YELLOW}[*]${NC} $1"; }
clear
echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}       SSH INJECTOR 2026 - INSTALACAO AUTOMATICA${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
echo ""
if [[ $EUID -ne 0 ]]; then
    print_err "Execute como root: sudo bash install.sh"
    exit 1
fi
print_ok "Root OK"
. /etc/os-release 2>/dev/null
print_ok "Sistema: $PRETTY_NAME"
print_info "Atualizando sistema..."
apt-get update -qq
apt-get upgrade -y -qq
print_ok "Sistema atualizado"
print_info "Instalando pacotes..."
apt-get install -y -qq openssh-server squid tinyproxy curl wget net-tools htop ufw fail2ban python3 git 2>/dev/null || true
print_ok "Pacotes instalados"
print_info "Configurando SSH..."
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak.$(date +%s) 2>/dev/null || true
cat > /etc/ssh/sshd_config << 'SSHCFG'
Port 22
AddressFamily any
ListenAddress 0.0.0.0
PermitRootLogin yes
PasswordAuthentication yes
PubkeyAuthentication yes
AllowAgentForwarding yes
AllowTcpForwarding yes
GatewayPorts yes
PermitTunnel yes
ClientAliveInterval 60
ClientAliveCountMax 3
TCPKeepAlive yes
Compression yes
MaxSessions 100
Protocol 2
Subsystem sftp /usr/lib/openssh/sftp-server
SSHCFG
systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null
print_ok "SSH configurado (SOCKS5 habilitado)"
print_info "Configurando Squid..."
SQUID_CONF=$(find /etc -name "squid.conf" 2>/dev/null | head -1)
[ -z "$SQUID_CONF" ] && SQUID_CONF="/etc/squid/squid.conf" && mkdir -p /etc/squid
cp "$SQUID_CONF" "${SQUID_CONF}.bak" 2>/dev/null || true
cat > "$SQUID_CONF" << 'SQCFG'
http_port 3128
acl all src 0.0.0.0/0
acl SSL_ports port 443 8443
acl Safe_ports port 80 21 443 70 210 1025-65535
acl CONNECT method CONNECT
http_access allow all
dns_nameservers 8.8.8.8 8.8.4.4
via off
forwarded_for delete
SQCFG
systemctl restart squid 2>/dev/null || true
systemctl enable squid 2>/dev/null || true
print_ok "Squid configurado (porta 3128)"
print_info "Configurando Tinyproxy..."
TINY_CONF=$(find /etc -name "tinyproxy.conf" 2>/dev/null | head -1)
[ -z "$TINY_CONF" ] && TINY_CONF="/etc/tinyproxy/tinyproxy.conf" && mkdir -p /etc/tinyproxy
cp "$TINY_CONF" "${TINY_CONF}.bak" 2>/dev/null || true
cat > "$TINY_CONF" << 'TPCFG'
Port 8080
Listen 0.0.0.0
Timeout 600
MaxClients 256
ConnectPort 80
ConnectPort 443
ConnectPort 8080
ConnectPort 8443
TPCFG
systemctl restart tinyproxy 2>/dev/null || true
systemctl enable tinyproxy 2>/dev/null || true
print_ok "Tinyproxy configurado (porta 8080)"
print_info "Configurando Firewall..."
ufw --force enable 2>/dev/null || true
ufw allow 22/tcp 2>/dev/null || true
ufw allow 3128/tcp 2>/dev/null || true
ufw allow 8080/tcp 2>/dev/null || true
ufw allow 80/tcp 2>/dev/null || true
ufw allow 443/tcp 2>/dev/null || true
ufw reload 2>/dev/null || true
print_ok "Firewall OK (22, 3128, 8080, 80, 443)"
print_info "Configurando Fail2ban..."
cat > /etc/fail2ban/jail.local << 'F2B'
[sshd]
enabled = true
port = ssh
maxretry = 3
bantime = 3600
F2B
systemctl restart fail2ban 2>/dev/null || true
systemctl enable fail2ban 2>/dev/null || true
print_ok "Fail2ban OK"
systemctl enable ssh 2>/dev/null || systemctl enable sshd 2>/dev/null
cat > /usr/local/bin/vps-test << 'VTEST'
#!/bin/bash
echo "══════════════════════════════════════"
echo "   VPS TEST - SSH Injector 2026"
echo "══════════════════════════════════════"
echo ""
echo -n "SSH:       "; systemctl is-active ssh 2>/dev/null || systemctl is-active sshd
echo -n "Squid:     "; systemctl is-active squid 2>/dev/null || echo "off"
echo -n "Tinyproxy: "; systemctl is-active tinyproxy 2>/dev/null || echo "off"
echo -n "Fail2ban:  "; systemctl is-active fail2ban 2>/dev/null || echo "off"
echo -n "Firewall:  "; ufw status 2>/dev/null | head -1
echo ""
echo "Portas:"
ss -tlnp | grep -E ":(22|3128|8080)" 2>/dev/null || netstat -tlnp | grep -E ":(22|3128|8080)"
echo ""
echo "IP: $(curl -s ifconfig.me)"
echo "══════════════════════════════════════"
VTEST
chmod +x /usr/local/bin/vps-test
cat > /usr/local/bin/vps-manager << 'VMGR'
#!/bin/bash
while true; do
clear
echo "══════════════════════════════════════"
echo "  VPS MANAGER - SSH Injector 2026"
echo "══════════════════════════════════════"
echo ""
echo "1. Status"
echo "2. Testar Proxies"
echo "3. Reiniciar Tudo"
echo "4. Logs SSH"
echo "5. Conexoes Ativas"
echo "0. Sair"
echo ""
read -p "Opcao: " o
case $o in
1) vps-test; read -p "Enter...";;
2) echo "Squid:"; curl -sx localhost:3128 -I http://google.com 2>&1|head -1; echo "Tinyproxy:"; curl -sx localhost:8080 -I http://google.com 2>&1|head -1; read -p "Enter...";;
3) systemctl restart ssh squid tinyproxy 2>/dev/null; echo "OK!"; read -p "Enter...";;
4) tail -20 /var/log/auth.log; read -p "Enter...";;
5) ss -tnp|grep -E ":(22|3128|8080)"; read -p "Enter...";;
0) exit;;
esac
done
VMGR
chmod +x /usr/local/bin/vps-manager
print_ok "Comandos criados: vps-test, vps-manager"
IP=$(curl -s ifconfig.me 2>/dev/null || echo "SEU_IP")
echo ""
echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}         INSTALACAO CONCLUIDA COM SUCESSO!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
echo ""
echo "  IP: $IP"
echo ""
echo "  Conectar:"
echo "    SSH SOCKS5:  ssh -D 1080 -N -C root@$IP"
echo "    Squid:       $IP:3128"
echo "    Tinyproxy:   $IP:8080"
echo "    HTTP Injector: Host=$IP Porta=8080"
echo ""
echo "  Comandos:"
echo "    vps-test     - Testar servicos"
echo "    vps-manager  - Gerenciador"
echo ""
echo "════════════════════════════════════════════════════════════"