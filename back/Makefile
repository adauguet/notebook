run:
	stack clean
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
	ssh -t notebook 'sudo chown -R notebook:notebook /var/www/notebook/backend/'
	ssh -t notebook 'sudo chmod -R 755 /var/www/notebook/backend/notebook-exe'

	# restart the service
	ssh -t notebook 'service notebook restart'

	# remove the bin
	rm notebook-exe

