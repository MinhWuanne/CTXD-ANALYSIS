local DispRangeTroop = class("DispRangeTroop", BattleCls.CDispTroop)

function DispRangeTroop:Shoot(targetLoc, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    local targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(targetLoc)

    --local targetPos = cc.pAdd(targetTroopEntity:GetWorldPosSandbox(), cc.p(math.random(-2, 2), math.random(-2, 2)))
    --self.hero:PlayShootArrow(targetPos, onShootingFunc, onHittingFunc)

    local function OnShooting()
        if BattleConstants.TroopType.GONG_JIAN_BING == self.type then
            AudioMgr.PlaySound("gongBingATK", false, true)
        elseif BattleConstants.TroopType.TOU_SHI_CHE == self.type then
            AudioMgr.PlaySound("catapultATK", false, true)
        end
        
        if nil ~= onShootingFunc then onShootingFunc() end
    end

    local function OnShootFinished()
        if nil ~= onShootFinishedFunc then onShootFinishedFunc() end
    end

    local function OnHitting()
        if BattleConstants.TroopType.GONG_JIAN_BING == self.type then
            AudioMgr.PlaySound("gongBingHIT", false, true)
        end

        if nil ~= onHittingFunc then onHittingFunc() end
    end

    local shotType
    if BattleConstants.TroopType.GONG_JIAN_BING == self.type then
       shotType = BattleConstants.ShotType.ARROW
    elseif BattleConstants.TroopType.TOU_SHI_CHE == self.type then
        shotType = BattleConstants.ShotType.ROCK
    end

    local candidateAvatars = {}
    local targetAvatar = nil
    local targetPos = nil

    for i, soldier in ipairs(self.soldiers) do
        DelayCallMgr.DelayCall(function()
            if #candidateAvatars <= 0 then
                candidateAvatars = table.copy(targetTroopEntity:GetDisplay():GetSoldiers())
                if false == targetTroopEntity:GetData().isSoldierTroop then
                    table.insert(candidateAvatars, targetTroopEntity:GetDisplay():GetHero())
                end
            end

            targetAvatar = table.remove(candidateAvatars, math.random(#candidateAvatars))
            targetPos = cc.pAdd(targetTroopEntity:GetDisplay():GetAvatarPosInFormation(targetAvatar, true), cc.p(math.random(-20, 20), math.random(-20, 20)))
            soldier:PlayShoot(shotType, {}, targetPos, 30, 30, OnShooting, OnShootFinished, OnHitting)

            OnShooting = nil
            OnShootFinished = nil
            OnHitting = nil
        end, math.random() * 0.15)
    end
end

return DispRangeTroop