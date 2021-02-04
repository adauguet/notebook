module github.com/adauguet/notebook-carddav

go 1.15

require (
	github.com/emersion/go-vcard v0.0.0-20191221110513-5f81fa0d3cc7
	github.com/gin-gonic/gin v1.6.3
	github.com/lib/pq v1.9.0
	github.com/stretchr/testify v1.7.0
	golang.org/x/crypto v0.0.0-20201221181555-eec23a3978ad
	gopkg.in/yaml.v2 v2.2.8
)

// replace github.com/emersion/go-webdav => github.com/adauguet/go-webdav v0.3.1-0.20210127142814-4deae5779949
