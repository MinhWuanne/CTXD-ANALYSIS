local EffLaser = class("EffLaser", BattleCls.CEffConnecter)

local _SCREEN_SCALE

function EffLaser:Init(color)
    local laser
    if HighWolfVer("1.0.9") then
        laser = wolf.DisplayEffect:CreateLaser(cc.p(0, 0), cc.p(0, 0))
        laser:SetLocalColor(color)
    else
        laser = BattleMgrCur:GetWolfNodePool():GetNode(BattleConstants.NodeType.NODE)
    end

    _SCREEN_SCALE = BattleStage.GetRootScale()

    BattleCls.CEffConnecter.Init(self, laser, 2)
end

function EffLaser:UpdateConnecterStartEnd_()
    if HighWolfVer("1.0.9") then
        local fromPos = cc.pSub(self.fromPos, self.node:GetParent():GetWorldPos())
        local toPos = cc.pSub(self.toPos, self.node:GetParent():GetWorldPos())

        self.node:DoLaser(
            cc.p(fromPos.x / _SCREEN_SCALE, fromPos.y / _SCREEN_SCALE),
            cc.p(toPos.x / _SCREEN_SCALE, toPos.y / _SCREEN_SCALE))
    end
end

return EffLaser