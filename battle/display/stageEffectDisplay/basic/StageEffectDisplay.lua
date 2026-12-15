local StageEffectDisplay = class("StageEffectDisplay")

function StageEffectDisplay:Init(node, name)
    self.node = node or display.newNode()

    self.name = name
    if nil ~= self.name then
        self.node:SetNodeName(name or self.name)
    end

    self.updateScale = false

    self.disposed = false
end

function StageEffectDisplay:Dispose()
    if true == self.disposed then return end

    BattleMgrCur.GetWolfNodePool():RecycleNode(self.node)
    self.node = nil

    self.disposed = true
end

function StageEffectDisplay:GetNode()
    return self.node
end

function StageEffectDisplay:Update(delta)
    if true == self.updateScale then
        local scale = BattleStage.CalcScalePerspective(self.node:GetWorldPos())
        self.node:SetLocalScale(cc.p(scale, scale))
    end
end

return StageEffectDisplay