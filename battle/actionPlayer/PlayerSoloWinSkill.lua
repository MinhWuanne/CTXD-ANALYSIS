local PlayerSoloWinSkill = class("PlayerSoloWinSkill", BattleCls.CPlayerAbstractSkill)

function PlayerSoloWinSkill:DoRun_()
    self:ControlRoundWithAct_()

    local function OnAttacking()
        self:RunHitEnemiesBySkillInfo_()
        self:RunBuffFriendsBySkillInfo_()
    end

    local function OnAttacked()
        self:WaitAllChildActFinishedAndFinishSelf_()
    end

    self.hero:PlayCloseAttack(OnAttacking, OnAttacked)
    AudioMgr.PlaySound("1v1", false, true)
end

return PlayerSoloWinSkill