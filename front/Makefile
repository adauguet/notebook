build:
	elm make src/Main.elm --output=elm.min.js

run:
	elm-live src/Main.elm --pushstate --port=8000 -- --output=elm.min.js

demo:
	elm-live src/Demo.elm --pushstate --port=8000 --start-page=demo.html -- --output=elm.min.js

analyse:
	elm-analyse -s -p 3001

test:
	elm-test

deploy_conf:
	scp prod.conf.js notebook:/var/www/notebook/front/conf.js

deploy_manually:
	elm make src/Main.elm --optimize --output=elm.min.js
	scp index.html elm.min.js notebook:/var/www/notebook/front/
	scp prod.conf.js notebook:/var/www/notebook/front/conf.js