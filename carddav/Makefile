deploy_conf:
	scp prod.conf.yaml notebook:/var/www/notebook/carddav/conf.yaml
	ssh -t notebook 'sudo systemctl restart notebook.carddav.service'