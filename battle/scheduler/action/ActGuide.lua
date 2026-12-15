local ActGuide = class("ActGuide", BattleCls.CActBase)

function ActGuide:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.GUIDE

    self.guideType = data.optType
    self.guideTime = 30

    self.dialogueId = data.dialogId
    self.dialogueTime = 30
end

return ActGuide