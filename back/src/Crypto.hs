module Crypto where

import ClassyPrelude
import Crypto.KDF.PBKDF2
import Crypto.Random
import Domain.Auth

generateSalt :: (MonadIO m) => Int -> m Salt
generateSalt size = do
  drg <- liftIO getSystemDRG
  let (bytes, _) = randomBytesGenerate size drg
  return $ Salt bytes

hashPassword :: (MonadIO m) => Password -> Salt -> m HashedPassword
hashPassword (Password password) (Salt salt) =
  return $ HashedPassword $ fastPBKDF2_SHA512 (Parameters 4096 32) (encodeUtf8 password) salt