{-# LANGUAGE DataKinds #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Servant.CarddavMethod where

import Servant

data CarddavMethod = PROPFIND | REPORT

instance ReflectMethod 'PROPFIND where
  reflectMethod _ = "PROPFIND"

instance ReflectMethod 'REPORT where
  reflectMethod _ = "REPORT"

type Propfind = Verb 'PROPFIND 200

type Report = Verb 'REPORT 200
