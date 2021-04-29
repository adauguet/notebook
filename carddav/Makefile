build:
	GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -ldflags "-s -w"

deploy_conf:
	scp prod.conf.yaml notebook:/var/www/notebook/carddav/conf.yaml
	ssh -t notebook 'sudo systemctl restart notebook.carddav.service'