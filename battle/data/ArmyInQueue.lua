local ArmyInQueue = class("ArmyInQueue")

function ArmyInQueue:Init(data)
    self.chiefHeroName = data["mainGeneralName"]
    self.playerName = data["name"]
    self.playerPic = data["pic"]
    self.playerId = data["pid"]
    self.playerLv = data["pLv"]
    self.forceId = data["forceId"]
    self.state = data["state"]
    self.chiefHeroPic = data["mainGeneralPic"]
    self.headframe = data["headframe"]
end

return ArmyInQueue