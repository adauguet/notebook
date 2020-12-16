module Domain.Address where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow

data Address = Address
  { addressStreet :: Text,
    addressStreetLine2 :: Text,
    addressPostalCode :: Text,
    addressCity :: Text,
    addressCountry :: Text
  }
  deriving (Show, Eq, Generic)

instance FromJSON Address where
  parseJSON = withObject "Address" $ \o ->
    Address
      <$> o .: "street"
      <*> o .: "street_line_2"
      <*> o .: "postal_code"
      <*> o .: "city"
      <*> o .: "country"

instance ToJSON Address where
  toJSON (Address street streetLine2 postalCode city country) =
    object
      [ "street" .= street,
        "street_line_2" .= streetLine2,
        "postal_code" .= postalCode,
        "city" .= city,
        "country" .= country
      ]

instance FromRow Address where
  fromRow = Address <$> field <*> field <*> field <*> field <*> field

instance FromField Address where
  fromField = fromJSONField