local replicated = game:GetService("ReplicatedStorage")
local Knit = require(replicated.Packages.Knit)

Knit.AddServices(script.services)
Knit.AddServices(script.services.player)

Knit.Start():andThen(function()
    print("Knit started from server")
end):catch(warn)