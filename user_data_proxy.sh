#!/bin/bash
set -eux

APP_PRIVATE_IP="${app_private_ip}"

yum update -y
yum install -y httpd mod_proxy_html

cat > /etc/httpd/conf.d/reverse-proxy.conf <<CONF
ProxyRequests Off
ProxyPreserveHost On
ProxyPass / http://$APP_PRIVATE_IP/
ProxyPassReverse / http://$APP_PRIVATE_IP/
CONF

cat > /var/www/html/proxy-health.html <<HTML
<html><body><h1>Proxy is running</h1><p>Forwarding to $APP_PRIVATE_IP</p></body></html>
HTML

systemctl enable httpd
systemctl restart httpd
