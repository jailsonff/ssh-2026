# 🚀 SSH Injector 2026

Configuracao automatica de VPS com SSH Tunneling, HTTP Proxy e HTTP Injector.

## Instalacao Rapida

```bash
sudo bash <(curl -fsSL https://raw.githubusercontent.com/jailsonff/ssh-2026/main/install.sh)
```

Ou com wget:

```bash
sudo bash <(wget -qO- https://raw.githubusercontent.com/jailsonff/ssh-2026/main/install.sh)
```

## Caracteristicas

- ✅ SSH SOCKS5 Tunneling
- ✅ Squid HTTP Proxy (porta 3128)
- ✅ Tinyproxy HTTP Proxy (porta 8080)
- ✅ HTTP Injector Support (Android)
- ✅ Firewall UFW
- ✅ Fail2ban Protection
- ✅ Gerenciador Interativo
- ✅ Testes Automaticos

## Comandos

```bash
vps-test       # Testar servicos
vps-manager    # Gerenciador interativo
```

## Conectar

### SSH SOCKS5 (Recomendado)
```bash
ssh -D 1080 -N -C root@SEU_VPS_IP
```
Configure navegador para SOCKS5: localhost:1080

### HTTP Proxy Squid
```
Host: SEU_VPS_IP
Porta: 3128
```

### HTTP Proxy Tinyproxy
```
Host: SEU_VPS_IP
Porta: 8080
```

### HTTP Injector (Android)
- App: HTTP Injector
- Host: SEU_VPS_IP
- Porta: 8080 ou 3128
- Tipo: HTTP Proxy

## Portas

| Porta | Servico | Uso |
|-------|---------|-----|
| 22 | SSH | Tunelamento SOCKS5 |
| 3128 | Squid | HTTP Proxy |
| 8080 | Tinyproxy | HTTP Proxy |
| 80 | HTTP | Trafego web |
| 443 | HTTPS | Trafego seguro |

## Requisitos

- Ubuntu 20.04+ ou Debian 10+
- Acesso root
- Conexao com internet
- 10 minutos

## Licenca

MIT - Jailson FF 2026