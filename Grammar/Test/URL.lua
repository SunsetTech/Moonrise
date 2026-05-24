local Pretty = require"Moonrise.Tools.Pretty"
local URL = arg[1]

unpack = unpack or table.unpack
table.unpack = table.unpack or unpack
require"Moonrise.Import.Install".All()
local Adapt = require"Moonrise.Adapt"

local URLGrammar = require"Moonrise.Grammar.URL";
local Success, Result = Adapt.Process(URLGrammar, "Raise", Adapt.Stream.String(URL), nil)
print(Success)
Pretty.Print(Result or {})
