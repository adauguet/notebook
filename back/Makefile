run:
	stack run

buildf:
	stack build --file-watch

testf:
	stack test --file-watch

deploy:
	# build and copy the file locally
	stack --docker build --copy-bins

	# upload files
	scp notebook-exe notebook:
	scp prod.conf.yaml notebook:conf.yaml

	# move files to the appropriate directory
	ssh -t notebook 'mv conf.yaml notebook-exe /var/www/notebook/backend/'

	# set permissions
	ssh -t notebook 'chmod -R 755 /var/www/notebook/backend/notebook-exe'

	# restart the service
	ssh -t notebook 'sudo systemctl restart notebook'

	# remove the bin
	rm notebook-exe

deploy_conf:
	scp prod.conf.yaml notebook:/var/www/notebook/backend/conf.yaml
	ssh -t notebook 'sudo systemctl restart notebook'