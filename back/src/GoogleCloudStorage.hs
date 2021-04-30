module GoogleCloudStorage where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Has
import Network.HTTP.Simple
import Network.HTTP.Types.Header
import Network.HTTP.Types.Status

data Config = Config
  { gcpBucket :: Text,
    gcpToken :: Text
  }
  deriving (Generic)

instance FromJSON Config where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

type GCS r m = (Has Config r, MonadIO m, MonadReader r m)

withConfig :: GCS r m => (Config -> m a) -> m a
withConfig action = do
  config <- asks getter
  action config

storeAvatar :: (GCS r m) => Text -> LByteString -> m (Either Text ())
storeAvatar name bytes = do
  withConfig $ \(Config bucket token) -> do
    let req =
          setRequestHeader hContentType ["image/png"] $
            setRequestBodyLBS bytes $
              setRequestBearerToken (encodeUtf8 token) $
                setRequestMethod "POST" $
                  parseRequest_ $ "https://storage.googleapis.com/upload/storage/v1/b/" <> unpack bucket <> "/o?uploadType=media&name=" <> unpack name
    res <- httpBS req
    if statusIsSuccessful $ getResponseStatus res
      then return $ Right ()
      else do
        traceShowM $ getResponseBody res
        return $ Left "could not send request"

deleteAvatar :: (GCS r m) => Text -> m (Either Text ())
deleteAvatar _ =
  return $ Right ()

setRequestBearerToken :: ByteString -> Request -> Request
setRequestBearerToken token =
  setRequestHeader hAuthorization ["Bearer " ++ token]