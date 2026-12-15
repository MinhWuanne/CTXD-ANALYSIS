local DispCloseTroop = class("DispCloseTroop", BattleCls.CDispTroop)

function DispCloseTroop:CloseAttack(onAttackingFunc, onAttackFinishedFunc)
    local function OnAttacking()
        if nil ~= onAttackingFunc then onAttackingFunc() end

        if  BattleConstants.TroopType.QING_QI_BING == self.type or
            BattleConstants.TroopType.HU_BAO_QI == self.type or
            BattleConstants.TroopType.QI_SHE_SHOU == self.type
        then
            AudioMgr.PlaySound("qiBingATK", false, true)
        elseif BattleConstants.TroopType.DAO_DUN_BING == self.type or
            BattleConstants.TroopType.CHANG_QIANG_BING == self.type or
            BattleConstants.TroopType.JING_WEI_JUN == self.type or
            BattleConstants.TroopType.MAN_ZU_BING == self.type or
            BattleConstants.TroopType.MENG_SHOU_DUI == self.type or
            BattleConstants.TroopType.QIANG_NU_BING == self.type or
            BattleConstants.TroopType.YUN_SHU_DUI == self.type or
            BattleConstants.TroopType.MU_REN == self.type or
            BattleConstants.TroopType.DAO_SHI == self.type or
            BattleConstants.TroopType.ZEI_BING == self.type
        then
            AudioMgr.PlaySound("buBingATK", false, true)
        elseif BattleConstants.TroopType.WU_NV == self.type then
            AudioMgr.PlaySound("wunvATK", false, true)
        end
    end

    if not self.owner:GetData().isSoldierTroop then
        self.hero:PlayCloseAttack(OnAttacking, onAttackFinishedFunc)
        for _, soldier in pairs(self.soldiers) do
            soldier:PlayCloseAttack()
        end
    
    else
        self.soldiers[1]:PlayCloseAttack(OnAttacking, onAttackFinishedFunc)
        for i = 2, #self.soldiers do
            self.soldiers[i]:PlayCloseAttack()
        end
    end
end

return DispCloseTroop