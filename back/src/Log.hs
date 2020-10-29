{-# LANGUAGE RecordWildCards #-}

module Log where

import ClassyPrelude hiding (Builder, fromString)
import Data.Text.Lazy.Builder
import Katip
import Katip.Core
import Katip.Format.Time
import Katip.Scribes.Handle

withKatip :: Environment -> (LogEnv -> IO a) -> IO a
withKatip environment app =
  bracket createLogEnv closeScribes app
  where
    createLogEnv = do
      logEnv <- initLogEnv "Notebook" environment
      stdoutScribe <- mkHandleScribeWithFormatter bracketFormat' ColorIfTerminal stdout (permitItem InfoS) V2
      registerScribe "stdout" stdoutScribe defaultScribeSettings logEnv

-- custom bracket format, removing Process ID and Thread ID
bracketFormat' :: LogItem a => ItemFormatter a
bracketFormat' withColor verb Item {..} =
  brackets nowStr
    <> brackets (mconcat $ map fromText $ intercalateNs _itemNamespace)
    <> brackets (fromText (renderSeverity' _itemSeverity))
    <> brackets (fromString _itemHost)
    <> mconcat ks
    <> maybe mempty (brackets . fromString . locationToString) _itemLoc
    <> fromText " "
    <> (unLogStr _itemMessage)
  where
    nowStr = fromText (formatAsLogTime _itemTime)
    ks = map brackets $ getKeys verb _itemPayload
    renderSeverity' severity =
      colorBySeverity withColor severity (renderSeverity severity)