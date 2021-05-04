module github.com/adauguet/notebook-carddav

go 1.15

require (
	cloud.google.com/go/storage v1.14.0
	github.com/emersion/go-vcard v0.0.0-20191221110513-5f81fa0d3cc7
	github.com/gin-contrib/cors v1.3.1
	github.com/gin-gonic/gin v1.6.3
	github.com/go-redis/redis/v7 v7.4.0
	github.com/lib/pq v1.9.0
	github.com/satori/go.uuid v1.2.0
	github.com/stretchr/testify v1.7.0 // indirect
	golang.org/x/crypto v0.0.0-20201221181555-eec23a3978ad
	golang.org/x/mod v0.4.2 // indirect
	golang.org/x/net v0.0.0-20210316092652-d523dce5a7f4 // indirect
	golang.org/x/sys v0.0.0-20210317091845-390168757d9c // indirect
	google.golang.org/api v0.42.0
	google.golang.org/genproto v0.0.0-20210315173758-2651cd453018 // indirect
	gopkg.in/yaml.v2 v2.2.8
)

// replace github.com/emersion/go-webdav => github.com/adauguet/go-webdav v0.3.1-0.20210127142814-4deae5779949
