#!/bin/bash
set -eux

yum update -y
yum install -y httpd
systemctl enable httpd
systemctl start httpd

cat > /var/www/html/index.html <<'HTML'
<!DOCTYPE html>
<html>
<head>
  <title>AppServer</title>
  <style>body{font-family:Arial;margin:40px;} .box{border:1px solid #ddd;padding:20px;border-radius:8px;}</style>
</head>
<body>
  <div class="box">
    <h1>Hello from the private AppServer instance!</h1>
    <p>This page is hosted on the EC2 instance in the private subnet.</p>
    <p>Traffic should reach this server only through proxy instances that are allowed by security group rules.</p>
  </div>
</body>
</html>
HTML
