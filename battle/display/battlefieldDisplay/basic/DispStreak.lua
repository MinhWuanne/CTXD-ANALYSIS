local DispStreak = class("DispStreak")

function DispStreak:Init(config, mover, side)
    self.mover = mover
    self.side = side

    self.streakPos = {}
    self.streakPos[BattleConstants.EffectLayer.UPPER] = {}
    self.streakPos[BattleConstants.EffectLayer.LOWER] = {}

    self.pool = {}

    for _, effectInfo in pairs(config.upper or {}) do
        if nil == effectInfo.side or self.side == effectInfo.side then
            self.streakPos[BattleConstants.EffectLayer.UPPER][effectInfo] = {}
        end
    end

    for _, effectInfo in pairs(config.lower or {}) do
        if nil == effectInfo.side or self.side == effectInfo.side then
            self.streakPos[BattleConstants.EffectLayer.LOWER][effectInfo] = {}
        end
    end

    self.started = false
end

function DispStreak:Dispose()
    for effectInfo, nodes in pairs(self.pool) do
        for _, node in pairs(nodes) do
            node:Dispose()
        end
    end
    self.pool = nil
    self.streakPos = nil
    self.mover = nil

    self.disposed = true
end

function DispStreak:Start()
    local moverPos = self.mover:GetWorldPosSandbox()
    for _, layer in pairs({BattleConstants.EffectLayer.UPPER, BattleConstants.EffectLayer.LOWER}) do
        for effectInfo, prePos in pairs(self.streakPos[layer]) do
            prePos.x  = moverPos.x
            prePos.y  = moverPos.y
        end
    end

    self.started = true
end

function DispStreak:Over()
    self.started = false
end

function DispStreak:Update(delta)
    if false == self.started then return end

    local moverPos = self.mover:GetWorldPosSandbox()
    local displacement
    local distance
    local stepNum
    local curPos
    local i

    for _, layer in pairs({BattleConstants.EffectLayer.UPPER, BattleConstants.EffectLayer.LOWER}) do
        for effectInfo, prePos in pairs(self.streakPos[layer]) do
            displacement = cc.pSub(moverPos, prePos)
            distance = cc.pGetLength(displacement)
            stepNum = math.floor(distance / effectInfo.deltaDist)
            if stepNum > 100 then stepNum = 100 end
            i = 1

            while i <= stepNum do
                curPos = cc.pAdd(prePos, cc.pMul(displacement, 1 / stepNum))
                local node = self:GetNode_(effectInfo)
                node:SetPosSandbox(curPos)
                prePos.x = curPos.x
                prePos.y = curPos.y
                if true == effectInfo.rotate then
                    node:GetNodeBattlefield():SetLocalRotate(cc.pGetAngle(displacement, cc.p(1, 0)))
                end
                BattleStage.AddNodeToLayer(layer, node, true)
                BattleHelper.PlayNodeCreatedByConfig(node, nil, nil, function()
                    BattleStage.RemoveNodeFromLayer(layer, node, false)
                    self:RecycleNode_(node, effectInfo)
                end)

                i = i + 1
            end
        end
    end
end

function DispStreak:GetNode_(effectInfo)
    local node
    if nil ~= self.pool[effectInfo] and #self.pool[effectInfo] > 0 then
        node = self.pool[effectInfo][1]
        table.remove(self.pool[effectInfo], 1)
    else
        node = BattleHelper.CreateNodeByConfig(effectInfo, false, self.side)
    end
    return node
end

function DispStreak:RecycleNode_(node, effectInfo)
    if true == self.disposed then
        node:Dispose()
    else
        if nil == self.pool[effectInfo] then
            self.pool[effectInfo] = {}
        end
        table.insert(self.pool[effectInfo], node)
    end
end

return DispStreak