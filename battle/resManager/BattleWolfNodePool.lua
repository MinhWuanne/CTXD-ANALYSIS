local BattleWolfNodePool = class("BattleWolfNodePool")

local _tableInsert = table.insert
local _tableRemove = table.remove
local _tableRemoveByValue = table.removebyvalue

function BattleWolfNodePool:ctor()
    self.poolSpawn = {}
    self.usings = {}
    self.customTypes = {}
end

function BattleWolfNodePool:InitPool(nodeType, num)
    self.poolSpawn[nodeType] = {}
    self:CreateNodes_(nodeType, num)
end

function BattleWolfNodePool:IsPoolInited(nodeType)
    return nil ~= self.poolSpawn[nodeType]
end

function BattleWolfNodePool:AddCustomNodeType(nodeType, createFunc, resetFunc)
    self.customTypes[nodeType] = {create = createFunc, reset = resetFunc}
end

function BattleWolfNodePool:Dispose()
    for _, node in pairs(self.usings) do
        if ConstantConfig.isDebug then
            print(node.dump)
        end
        node._nodeType = nil
        if ConstantConfig.isDebug then
            node.dump = nil
        end
        node:UnActive()
    end
    self.usings = nil

    for _, pool in pairs(self.poolSpawn) do
        for _, node in pairs(pool) do
            node._nodeType = nil
            node:UnActive()
        end
    end
    self.poolSpawn = nil

    self.customTypes = nil
end

function BattleWolfNodePool:GetNode(nodeType)
    if nil == next(self.poolSpawn[nodeType]) then
        self:CreateNodes_(nodeType, 1)
    end

    local node = _tableRemove(self.poolSpawn[nodeType], 1)
    if ConstantConfig.isDebug then
        node.dump = debug.traceback()
    end
    _tableInsert(self.usings, node)

    return node
end

function BattleWolfNodePool:RecycleNode(node)
    if node._nodeType then
        if self.customTypes[nodeType] then
            self.customTypes[nodeType].reset(node)
        else
            node:IdentityAll()
        end

        _tableRemoveByValue(self.usings, node)
        _tableInsert(self.poolSpawn[node._nodeType], node)
    
    else
        node:UnActive()
    end
end

function BattleWolfNodePool:CreateNodes_(nodeType, num)
    local node
    for i = 1, num do
        if self.customTypes[nodeType] then
            node = self.customTypes[nodeType].create()
        else
            if BattleConstants.NodeType.NODE == nodeType then
                node = display.newNode()
            elseif BattleConstants.NodeType.FRAME == nodeType then
                node = display.newFrame()
            elseif BattleConstants.NodeType.DRAGON_BONES == nodeType then
                node = display.newDragonBones()
            elseif BattleConstants.NodeType.ACTION == nodeType then
                node = display.newAction()
            end
        end

        node:NotReleaseByParent()
        node._nodeType = nodeType
        _tableInsert(self.poolSpawn[nodeType], node)
    end
end

return BattleWolfNodePool
