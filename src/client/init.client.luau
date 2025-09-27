local replicated = game:GetService("ReplicatedStorage")
local Knit = require(replicated.Packages.Knit)

Knit.AddControllers(script.controllers)
Knit.AddControllers(script.controllers.player)

Knit.Start():andThen(function()
    print("Knit started from client")
end):catch(warn)