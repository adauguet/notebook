package service

import (
	"fmt"
	"io"
	"path"

	"github.com/adauguet/notebook-carddav/domain"
)

type AvatarService struct {
	Database   domain.Database
	AvatarRepo domain.AvatarRepo
	Namer      domain.Namer
}

func (s AvatarService) SetAvatar(file io.Reader, userId int64) (string, error) {

	cu, err := s.Database.GetCurrentUserById(userId)
	if err != nil {
		return "", fmt.Errorf("could not get current user by id: %v", err)
	}

	filename := s.Namer.Create()

	urlStr, err := s.AvatarRepo.Store(file, filename)
	if err != nil {
		return "", fmt.Errorf("could not store avatar: %v", err)
	}

	if cu.AvatarURL != nil {
		err = s.AvatarRepo.Delete(path.Base(*cu.AvatarURL))
		if err != nil {
			fmt.Printf("could not delete avatar: %v", err)
		}
	}

	err = s.Database.UpdateAvatarURL(userId, urlStr)
	if err != nil {
		return "", fmt.Errorf("could not update avatar: %v", err)
	}

	return urlStr, nil
}

func (s AvatarService) SetCardImage(file io.Reader, userId int64, cardId int64) (string, error) {

	card, err := s.Database.GetCardById(userId, cardId)
	if err != nil {
		return "", fmt.Errorf("could not get card by id: %v", err)
	}

	filename := s.Namer.Create()

	urlStr, err := s.AvatarRepo.Store(file, filename)
	if err != nil {
		return "", fmt.Errorf("could not store card image: %v", err)
	}

	if card.AvatarURL != nil {
		err := s.AvatarRepo.Delete(path.Base(*card.AvatarURL))
		if err != nil {
			fmt.Printf("could not delete card image: %v", err)
		}
	}

	err = s.Database.UpdateCardImageURL(userId, cardId, urlStr)
	if err != nil {
		return "", fmt.Errorf("could not update card image url: %v", err)
	}

	return urlStr, nil
}

func (s AvatarService) DeleteAvatar(userId int64) error {

	cu, err := s.Database.GetCurrentUserById(userId)
	if err != nil {
		return fmt.Errorf("could not get current user by id: %v", err)
	}

	if cu.AvatarURL != nil {
		err = s.AvatarRepo.Delete(path.Base(*cu.AvatarURL))
		if err != nil {
			return fmt.Errorf("could not delete avatar: %v", err)
		}
	}

	return nil
}
