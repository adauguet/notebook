build:
	GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -ldflags "-s -w"

deploy_conf:
	scp prod.conf.yaml notebook:/var/www/notebook/carddav/conf.yaml
	scp notebook-307416-6a8b3f1fa3e6.json notebook:/var/www/notebook/carddav
	ssh -t notebook 'sudo systemctl restart notebook.carddav.service'

run:
	go run main.go