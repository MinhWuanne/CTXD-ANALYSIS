local PlayerFengJuanCanYun = class("PlayerFengJuanCanYun", BattleCls.CPlayerCommonSkill)

function PlayerFengJuanCanYun:OnInfoEvent_(eventName, params, callback)
    if "BUFF_SELF" == eventName then
        self:BuffSelf_(callback)
    elseif "HIDE_HERO_AND_CREATE_VORTEX" == eventName then
        self:HideHeroAndCreateVortex_(callback)
    elseif "SHOW_HERO" == eventName then
        self:ShowHero_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerFengJuanCanYun:BuffSelf_(callback)
    local function IsBuffSelfAct(act)
        if act.srcTroop == self.act.srcTroop and BattleConstants.ActType.ADD_BUFF == act.type and not act.started then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if  (BattleConstants.BuffCmdType.ATTR == buffCmd.type and BattleConstants.BuffCmdAttrType.ATT_DECREASE == buffCmd.attr) or
                    (BattleConstants.BuffCmdType.ATTR == buffCmd.type and BattleConstants.BuffCmdAttrType.DEF_INCREASE == buffCmd.attr)
                then
                    return true
                end
            end
        end

        return false
    end

    self:PlayChildActs_(self.act:SearchActChildren(function(act)
        return IsBuffSelfAct(act)
    end), callback)
end

function PlayerFengJuanCanYun:HideHeroAndCreateVortex_(callback)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(self.skillInfo.vortex.file)
    node:SetDragonBones(self.skillInfo.vortex.res)
    
    local scale = 1 / (ResScaleTable[self.skillInfo.vortex.file] or 1)
    node:SetLocalScale(cc.p(scale, scale))
    
    local vortex = BattleCls.CDispVortex.new()
    vortex:Init(node, self.skillInfo.vortex.vortexParams.velocity, self.skillInfo.vortex.vortexParams.radius,
        self.skillInfo.vortex.vortexParams.altitude, self.skillInfo.vortex.vortexParams.avatatInProbability,
        self.skillInfo.vortex.vortexParams.seek, self.skillInfo.vortex.vortexParams.gravity)

    local targetEntities = {}
    for _, loc in pairs(self.enemyLocs) do
        table.insert(targetEntities, BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc))
    end
    vortex:SetTargetTroops(targetEntities)

    BattleStage.AddNodeToSky(vortex, true)
    vortex:SetPosSandbox(self.hero:GetWorldPosSandbox())
    vortex:SetHeight(150)

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushDelay(0.5)
    funcChain:PushFunc(function(callback) vortex:MoveInSandbox(BattleHelper.GetPosByConfig({x = 0, y = 600}, self.side), 1.7, "DoEaseInOut", {2}, callback) end)
    funcChain:PushFunc(function(callback) vortex:MoveInSandbox(BattleHelper.GetPosByConfig({x = 0, y = 200}, self.side), 1.4, "DoEaseInOut", {2}, callback) end) 
    funcChain:Run(function()
        vortex:Stop()

        if vortex:GetAvatarsNum() <= 0 then
            BattleStage.RemoveNodeFromSky(vortex, true) 
        else
            vortex:AddEventListener(BattleConstants.EventType.VORTEX_ALL_AVATARS_DEAD, function()
                BattleStage.RemoveNodeFromSky(vortex, true) 
            end)
        end

        if nil ~= callback then callback() end
    end)

    node:Play()

    DelayCallMgr.DelayCall(function()
        self.hero:FadeOut(0.3)
    end, 0.2)
end

function PlayerFengJuanCanYun:ShowHero_(callback)
    self.hero:FadeIn(0.3, callback)
end

return PlayerFengJuanCanYun