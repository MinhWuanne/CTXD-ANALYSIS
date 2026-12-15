local ActOccupyCD = class("ActOccupyCD", BattleCls.CActBase)

function ActOccupyCD:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)
    
    self.type = BattleConstants.ActType.OCCUPY_CD

    self.cd = data["occupyCd"]
    if data["occupyCdLeft"] then
        self.cdLeft = data["occupyCdLeft"]
    else
        self.cdLeft = self.cd
    end

    self.timestamp = os.clock()
end

function ActOccupyCD:InitChildren_(data)
    self.childrenFinished = true
end

function ActOccupyCD:RemoveCD()
    if nil ~= self.player then
        self.player:RemoveCD()
    end
end

return ActOccupyCD