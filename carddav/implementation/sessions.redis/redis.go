package redis

import (
	"fmt"
	"strconv"

	"github.com/adauguet/notebook-carddav/domain"
	"github.com/go-redis/redis/v7"
)

type sessionRepo struct {
	client *redis.Client
}

func New() domain.SessionRepo {
	client := redis.NewClient(&redis.Options{
		Addr:     "localhost:6379",
		Password: "", // no password set
		DB:       0,  // use default DB
	})
	return sessionRepo{client: client}
}

func (sr sessionRepo) Check(sessionId string) (int64, error) {
	uIdStr, err := sr.client.Get(sessionId).Result()
	if err == redis.Nil {
		return 0, fmt.Errorf("could not retrieve key sessionId")
	} else if err != nil {
		return 0, fmt.Errorf("could not get userId for sessionId: %v", err)
	}
	userId, err := strconv.ParseInt(uIdStr, 10, 64)
	if err != nil {
		return 0, fmt.Errorf("could not parse userId to int64: %v", err)
	}
	return userId, nil
}
