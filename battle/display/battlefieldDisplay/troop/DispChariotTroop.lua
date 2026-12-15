local DispChariotTroop = class("DispChariotTroop", BattleCls.CDispTroop)

function DispChariotTroop:Init(owner)
    self.flyingHeight = BattleConfig.GetChariotHeight(owner:GetData().type)
    self.flying = self.flyingHeight > 0
   
    BattleCls.CDispTroop.Init(self, owner, "Data/Art/Action/role/car/", nil, BattleCls.CDispChariot)
end

function DispChariotTroop:Dispose()
    if self.flying then
        for _, avatar in pairs(self.avatarsOutOfFormationAlready) do
            BattleStage.RemoveNodeFromSky(avatar, true)
        end
        self.avatarsOutOfFormationAlready = {}
    end

    BattleCls.CDispTroop.Dispose(self)

    self.flying = nil
    self.flyingHeight = nil
end

function DispChariotTroop:CreateHero_()
    self.hero = self.heroClass.new()
    self.hero:Init(self, self.HERO_ACTION_RES_PATH, self.owner:GetData().heroPic, self.idleActionEnabled)

    local scale = cc.p(BattleConfig.Chariot.SCALE_MULTIPLE, BattleConfig.Chariot.SCALE_MULTIPLE)
    self.hero:SetDefaultScale(scale)

    self.layerAvatars:AddChild(self.hero)
    self.hero:SetPosSandbox(self:GetAvatarPosInFormation(self.hero))

    if self.flying then
        self.hero:SetHeight((self.flyingHeight - self:GetWorldHeight()) / self:GetScaleSandbox().x)
    end

    self.hero:ChangeStateIdle_()
end

function DispChariotTroop:DoPutAvatarOutOfFormation_(avatar)
    BattleCls.CDispTroop.DoPutAvatarOutOfFormation_(self, avatar)

    if self.flying then
        BattleStage.RemoveNodeFromUnitLayer(avatar, false)
        BattleStage.AddNodeToSky(avatar, true)
    end
end

function DispChariotTroop:DoPutAvatarInFormation_(avatar)
    if self.flying then
        BattleStage.RemoveNodeFromSky(avatar, false)
        BattleStage.AddNodeToUnitLayer(avatar, true)
    end

    BattleCls.CDispTroop.DoPutAvatarInFormation_(self, avatar)
end

return DispChariotTroop