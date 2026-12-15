local EffCurbChain = class("EffLaser", BattleCls.CEffConnecter)

function EffCurbChain:Init(chainConfig)
    local container = BattleMgrCur.wolfNodePool:GetNode(BattleConstants.NodeType.NODE)
    container:SetAnchorPoint(cc.p(0, 0.5))

    self.chainConfig = chainConfig

    BattleCls.CEffConnecter.Init(self, container, 4)

    self.chainPool = {}
    self.chainUsing = {}
end

function EffCurbChain:Dispose()
    for _, chain in pairs(self.chainUsing) do
        chain:LeaveParent()
        self:RecycleOneChain_(chain)
    end 
    self.chainUsing = nil

    BattleCls.CEffConnecter.Dispose(self)

    for _, chain in pairs(self.chainPool) do
        BattleMgrCur.wolfNodePool:RecycleNode(chain, BattleConstants.NodeType.DRAGON_BONES)
    end
    self.chainPool = nil

    self.chainConfig = nil
end

function EffCurbChain:UpdateConnecterStartEnd_()
    local dist = cc.pGetDistance(self.fromPos, self.toPos) / BattleStage.GetRootScale()
    local chainLength = self.chainConfig.length

    local num = math.floor(dist / chainLength)

    for i = num + 1, #self.chainUsing do
        self:RecycleOneChain_(self.chainUsing[i])
        self.chainUsing[i] = nil
    end
    
    for i = 1, #self.chainUsing do
        self.chainUsing[i]:SetLocalPos(cc.p((num - i + 0.5) * chainLength, 0))
    end

    for i = #self.chainUsing + 1, num do
        self.chainUsing[i] = self:GetOneChain_()

        self.node:AddChild(self.chainUsing[i])
        self.chainUsing[i]:SetLocalPos(cc.p((num - i + 0.5) * chainLength, 0))

        self.chainUsing[i]:Play()
    end

    self.node:SetLocalScale(cc.p(dist / (num * chainLength), 1))
    self.node:SetWorldPos(self.fromPos)
    self.node:SetLocalRotate(- math.atan2(self.toPos.y - self.fromPos.y, self.toPos.x - self.fromPos.x) / math.pi * 180)
end

function EffCurbChain:GetOneChain_()
    if nil ~= next(self.chainPool) then
        return table.remove(self.chainPool, 1)
    
    else
        local chain = BattleMgrCur.wolfNodePool:GetNode(BattleConstants.NodeType.DRAGON_BONES)
        chain:SetFileInfo(self.chainConfig.node.file)
        chain:SetDragonBones(self.chainConfig.node.res)
        chain:Play()
        return chain
    end
end

function EffCurbChain:RecycleOneChain_(chain)
    chain:Stop()
    table.insert(self.chainPool, chain)
end

return EffCurbChain