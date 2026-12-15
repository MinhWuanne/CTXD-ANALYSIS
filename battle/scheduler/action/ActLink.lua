local ActLink = class("ActLink", BattleCls.CActBase)

function ActLink:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.buffId = data["buffId"]
    self.uId = data["uid"]
    self.linkType = data["linkType"] or BattleConstants.BuffCmdLinkingType.DAMAGE_TRANSFER

    self.type = BattleConstants.ActType.LINK

end

return ActLink