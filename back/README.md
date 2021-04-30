# notebook

Do not forget to install postgresql and redis before running the service.scp

## PostgreSQL

### Install posgresql on debian
```bash
apt install postgresql postgresql-client
```
source: https://wiki.debian.org/PostgreSql

### Add a regular system user account
Create a regular system user account using adduser (skip this step to use an existing account):
```bash
adduser notebook # from regular shell
```
Connect to database and create a new database user and a database:
```bash
su - postgres
createuser --pwprompt mypguser    # from regular shell
createdb -O mypguser mypgdatabase
```
Connect as user mypguser to new database
```bash
su - mypguser
psql mypgdatabase
```
or, if the OS user name is not the same as the database user name:
```bash
psql -d mypgdatabase -h localhost -U mypguser
```
source: https://wiki.debian.org/PostgreSql

## Redis

Install Redis.
```bash
sudo apt update
sudo apt install redis-server
```
Check that the service is running.
```
sudo systemctl status redis-server
```

## Deploy

### Build for linux with Docker integration

```
stack --docker build
```

Get the binary, in the `.stack-work/install` folder upload it via scp.

### Upload files
```bash
scp notebook-exe notebook:notebook-exe
scp prod.conf.yaml notebook:conf.yaml
```

### Move files into `/var/www/notebook/backend/`
```bash
mv conf.yaml /var/www/notebook/backend/
mv notebook-exe /var/www/notebook/backend/
```

### Set permissions on folder and files
```zsh
sudo chown -R notebook:notebook /var/www/notebook/backend/
sudo chmod -R 755 /var/www/notebook/backend/notebook-exe
```
reload service
```
service notebook restart
service notebook status
```
## Create `notebook.service`

`/etc/systemd/system/notebook.service`
```
[Unit]
Description=Notebook Backend
After=network.target

[Service]
Type=simple
Restart=on-failure
RestartSec=10
StartLimitIntervalSec=60
WorkingDirectory=/var/www/notebook/backend
ExecStart=/var/www/notebook/backend/notebook-exe

; User and group the process will run as
User=notebook
Group=notebook

[Install]
WantedBy=multi-user.target
```

## Create `notebook.carddav.service`

`/etc/systemd/system/notebook.carddav.service`
```
[Unit]
Description=Notebook CardDAV Server
After=network.target

[Service]
Type=simple
Restart=on-failure
RestartSec=10
StartLimitIntervalSec=60
WorkingDirectory=/var/www/notebook/carddav
ExecStart=/var/www/notebook/carddav/notebook-carddav

; User and group the process will run as
User=notebook
Group=notebook

[Install]
WantedBy=multi-user.target
```

## Watch logs live

`sudo journalctl -f -u notebook -b`
`sudo journalctl -f -u notebook.carddav -b`

## Caddy

The Caddyfile is located at `/etc/caddy/Caddyfile`.

```
corepertoire.com

handle /api/* {
	uri strip_prefix /api
	reverse_proxy localhost:3000
}

handle /carddav/* {
    reverse_proxy localhost:3001
}

redir /.well-known/carddav /carddav permanent

handle {
	root * /var/www/notebook/front
	encode gzip zstd
	try_files {path} {path}/ /index.html
	file_server
}
```

### Check `caddy.service` status

```bash
systemctl status caddy
```

### Restart `caddy.service` status

First use `root` user. Password is in the keychain.
```bash
su - root
```

```
systemctl restart caddy.service
```