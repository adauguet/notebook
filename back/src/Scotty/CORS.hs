module Scotty.CORS where

import ClassyPrelude hiding (delete)
import Network.Wai (Middleware)
import Network.Wai.Middleware.Cors

middleware :: Middleware
middleware =
  cors $
    const $
      Just $
        simpleCorsResourcePolicy
          { corsOrigins = Just (["http://localhost:8000"], True),
            corsMethods = ["OPTIONS", "GET", "POST", "DELETE", "PUT"],
            corsRequestHeaders = ["Origin", "Content-Length", "Content-Type", "authorization"]
          }
