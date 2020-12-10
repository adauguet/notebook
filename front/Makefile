build:
	elm make src/Main.elm --output=elm.min.js

run:
	elm-live src/Main.elm --pushstate --port=8000 -- --output=elm.min.js

analyse:
	elm-analyse -s -p 3001

test:
	elm-test

deploy:
	elm make src/Main.elm --optimize --output=elm.min.js

	scp index.html notebook:index.html
	scp elm.min.js notebook:elm.min.js
	scp prod.conf.js notebook:conf.js

	ssh -t root@notebook 'sudo rm -rf /var/www/notebook/front/* && sudo mv elm.min.js index.html conf.js /var/www/notebook/front/'