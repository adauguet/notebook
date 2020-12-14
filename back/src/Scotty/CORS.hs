module Scotty.CORS where

import ClassyPrelude hiding (delete)
import Network.Wai (Middleware)
import Network.Wai.Middleware.Cors

middleware :: [Origin] -> Middleware
middleware origins =
  cors $
    const $
      Just $
        simpleCorsResourcePolicy
          { corsOrigins = Just (origins, True),
            corsMethods = ["OPTIONS", "GET", "POST", "DELETE", "PUT"],
            corsRequestHeaders = ["Origin", "Content-Length", "Content-Type", "authorization"]
          }
