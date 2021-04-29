package gcs

import (
	"context"
	"fmt"
	"io"
	"time"

	"cloud.google.com/go/storage"
	"github.com/adauguet/notebook-carddav/domain"
	"google.golang.org/api/option"
)

type Config struct {
	JSONFilePath string `yaml:"json_file_path"`
	Bucket       string `yaml:"bucket"`
}

type repo struct {
	ctx    context.Context
	bh     *storage.Client
	bucket string
}

func New(conf Config) (domain.AvatarRepo, error) {
	ctx := context.Background()
	client, err := storage.NewClient(ctx, option.WithScopes(storage.ScopeReadWrite), option.WithCredentialsFile(conf.JSONFilePath))
	if err != nil {
		return repo{}, fmt.Errorf("could not create storage client: %v", err)
	}
	return repo{
		ctx:    ctx,
		bh:     client,
		bucket: conf.Bucket,
	}, nil
}

func (r repo) Store(reader io.Reader, filename string) (string, error) {
	ctx, cancel := context.WithTimeout(r.ctx, time.Second*50)
	defer cancel()

	w := r.bh.Bucket(r.bucket).Object(filename).NewWriter(ctx)
	if _, err := io.Copy(w, reader); err != nil {
		return "", fmt.Errorf("could not copy file to writer: %v", err)
	}

	if err := w.Close(); err != nil {
		return "", fmt.Errorf("could not close writer: %v", err)
	}

	return "https://storage.googleapis.com/" + r.bucket + "/" + filename, nil
}

func (r repo) Delete(name string) error {
	return r.bh.Bucket(r.bucket).Object(name).Delete(r.ctx)
}
