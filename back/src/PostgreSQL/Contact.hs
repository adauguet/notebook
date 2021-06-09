module PostgreSQL.Contact where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import qualified Domain.Types as D
import PostgreSQL.Common
import PostgreSQL.ContactCard
import PostgreSQL.ContactUser

selectContacts :: PG r m => D.CurrentUserId -> m (Either Text [D.Contact])
selectContacts uId = do
  res <- try $
    withTrans $ \connection -> do
      contactUsersData <- selectContactUsers' connection uId
      contactUsers <- fmap D.ContactUser <$> mapM (hydrateUser connection) contactUsersData
      contactCardsData <- selectContactCardDatas connection uId
      contactCards <- fmap D.ContactCard <$> mapM (hydrateCard connection) contactCardsData
      return $ contactUsers ++ contactCards
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select contacts" <> tshow e
    Right contacts ->
      return $ Right contacts