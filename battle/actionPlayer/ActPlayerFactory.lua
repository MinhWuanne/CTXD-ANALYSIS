ActPlayerFactory = ActPlayerFactory or {}

function ActPlayerFactory.CreateActPlayer(act)
    local player = nil
    print("ActPlayerFactory.CreateActPlayer")
    print(act.skillId)
    if BattleConstants.ActType.SKILL == act.type then
        local troop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(act.srcTroop):GetData()

        if troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.DISAPPEARED) then
            player = BattleCls.CPlayerBase.new()

        elseif 0 == act.skillId then
            player = BattleCls.CPlayerBase.new()

        elseif BattleConstants.SkillType.ATTACK == act.skillType then
            if troop.isRangeTroop then
                player = BattleCls.CPlayerRangeAttack.new()
            else
                player = BattleCls.CPlayerCloseAttack.new()
            end
        
        elseif BattleConstants.SkillType.ORDINARY == act.skillType then
            if troop.isResourceTroop then
                player = BattleCls.CPlayerResTroopSkill.new()
            elseif troop.isSoldierTroop then
                if BattleConstants.TROOP_LOC_NONE ~= act.targetTroop then
                    if troop.isRangeTroop then
                        player = BattleCls.CPlayerRangeAttack.new()
                    else
                        player = BattleCls.CPlayerCloseAttack.new()
                    end
                else
                    player = BattleCls.CPlayerCommonSkill.new()
                end
            else
                if BattleConstants.SkillId.BA_MEN_JIN_SUO == act.skillId then
                    player = BattleCls.CPlayerBaMenJinSuo.new()
                elseif BattleConstants.SkillId.PI_LI_DAN == act.skillId then
                    player = BattleCls.CPlayerTianDiTongShou.new() 
                elseif BattleConstants.SkillId.SHUI_LIU_PO == act.skillId 
                    or BattleConstants.SkillId.SHUI_LIU_PO1 == act.skillId  then
                    player = BattleCls.CPlayerHaiXiaoFengJuan.new()
                elseif BattleConstants.SkillId.YUAN_HUN_CHAN_RAO == act.skillId then
                    player = BattleCls.CPlayerYuanHunChanRao.new()
                elseif BattleConstants.SkillId.FEI_HONG_HENG_JIANG == act.skillId then
                    player = BattleCls.CPlayerFeiHongHengJiang.new()
                elseif BattleConstants.SkillId.ZHI_HUO_XI == act.skillId then
                    player = BattleCls.CPlayerZhiHuoXi.new()
                elseif BattleConstants.SkillId.YIN_YANG_LIAN_JI == act.skillId then
                    player = BattleCls.CPlayerYinYangLianJi.new()
                -- elseif BattleConstants.SkillId.MENG_HU_PAO_XIAO == act.skillId then
                --     local hasEvolved, buffCmd = troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.EVOLVATION)
                --     if hasEvolved then
                --         if buffCmd.level >= 2 then
                --             player = BattleCls.CPlayerQiaoShanZhenHuEvolvation2.new()
                --         else
                --             player = BattleCls.CPlayerQiaoShanZhenHuEvolvation1.new()
                --         end
                --     else
                --         player = BattleCls.CPlayerQiaoShanZhenHuEvolvation1.new()
                --     end
                elseif BattleConstants.SkillId.ZHI_GE_XING_REN == act.skillId then
                    player = BattleCls.CPlayerZhiGeXingRen.new()
                elseif BattleConstants.SkillId.FENG_LEI_JIAN == act.skillId then
                    player = BattleCls.CPlayerFengLeiJian.new()
                elseif BattleConstants.SkillId.FENG_HOU_BA_ZHEN == act.skillId then
                    player = BattleCls.CPlayerFengHouBaZhen.new()
                elseif BattleConstants.SkillId.MENG_YAN == act.skillId then
                    player = BattleCls.CPlayerXingRiJianLao.new()
                else
                    player = BattleCls.CPlayerCommonSkill.new()
                end
            end

        elseif BattleConstants.SkillType.TRIGGER == act.skillType then
            if BattleConstants.SkillId.NIE_PAN == act.skillId or BattleConstants.SkillId.REVIVE == act.skillId then
                player = BattleCls.CPlayerNiePan.new()
            elseif BattleConstants.SkillId.BAI_HU_HU_SHEN == act.skillId then
                player = BattleCls.CPlayerBaiHuHuShen.new()
            elseif BattleConstants.SkillId.YU_XI_HU_SHEN == act.skillId then
                player = BattleCls.CPlayerYuXiHuShen.new()
            elseif BattleConstants.SkillId.REN_ZHE_WU_DI == act.skillId then
                player = BattleCls.CPlayerRenZheWuDi.new()
            elseif BattleConstants.SkillId.FENG_HUANG_YU_YI == act.skillId then
                player = BattleCls.CPlayerFengHuangYuYi.new()

            elseif BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE == act.skillId then
                player = BattleCls.PlayerBuffPhoenixPlumageAbsorbDamage.new()
            
            else
                player = BattleCls.CPlayerCommonSkill.new()
            end

        elseif BattleConstants.SkillType.BUFF == act.skillType then
            if BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE == act.skillId then
                player = BattleCls.PlayerBuffPhoenixPlumageStrengthenSelf.new()
            else
                player = BattleCls.CPlayerBuffExecute.new()
            end

        elseif BattleConstants.SkillType.ULTIMATE == act.skillType then
            if BattleConstants.SkillId.NIE_PAN == act.skillId then
                player = BattleCls.CPlayerNiePan.new()
            elseif BattleConstants.SkillId.DI_LIE_YI_JI == act.skillId then
                player = BattleCls.CPlayerDiLieYiJi.new()
            elseif BattleConstants.SkillId.HOU_YI_SHE_RI == act.skillId then
                player = BattleCls.CPlayerHouYiSheRi.new()
            elseif BattleConstants.SkillId.YI_QI_DANG_QIAN == act.skillId then
                player = BattleCls.CPlayerYiQiDangQian.new()
            elseif BattleConstants.SkillId.QI_JIN_QI_CHU == act.skillId then
                player = BattleCls.CPlayerQiJinQiChu.new()
            elseif BattleConstants.SkillId.BAI_ZHAN_BAI_SHENG == act.skillId then
                player = BattleCls.CPlayerBaiZhanBaiSheng.new()
            elseif BattleConstants.SkillId.TIAN_SHENG_LI_ZHI == act.skillId then
                player = BattleCls.CPlayerTianShengLiZhi.new()
            elseif BattleConstants.SkillId.BAI_YI_DU_JIANG == act.skillId then
                player = BattleCls.CPlayerBaiYiDuJiang.new()
            elseif BattleConstants.SkillId.SHUANG_LENG_CHANG_HE == act.skillId then
                player = BattleCls.CPlayerShuangLengChangHe.new()
            elseif BattleConstants.SkillId.YE_HUO_LIAO_YUAN == act.skillId then
                player = BattleCls.CPlayerYeHuoLiaoYuan.new()
            elseif BattleConstants.SkillId.HAI_XIAO_FENG_JUAN == act.skillId or BattleConstants.SkillId.HAI_XIAO_FENG_JUAN1 == act.skillId then
                player = BattleCls.CPlayerHaiXiaoFengJuan.new()
            elseif BattleConstants.SkillId.TIAN_DI_TONG_SHOU == act.skillId then
                player = BattleCls.CPlayerTianDiTongShou.new()
            elseif BattleConstants.SkillId.QING_LONG_BAI_WEI == act.skillId then
                player = BattleCls.CPlayerQingLongBaiWei.new()
            elseif BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG == act.skillId then
                player = BattleCls.CPlayerLongHuangTianJiang.new()
            elseif BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY == act.skillId then
                local acts = act:SearchActTree(function(childAct)
                    return  BattleConstants.ActType.DIE == childAct.type and
                            act.targetTroop == childAct.srcTroop and
                            not BattleMgrCur.troopMgr:GetTroopEntityByLoc(childAct.srcTroop):GetData().isSoldierTroop
                end)
                if #acts > 0 then
                    player = BattleCls.CPlayerLongHuangTianJiangStoryExecute.new()
                else
                    player = BattleCls.CPlayerCommonSkill.new()
                end
            elseif BattleConstants.SkillId.WAN_FU_MO_DI == act.skillId then
                player = BattleCls.CPlayerWanFuMoDi.new()
            elseif BattleConstants.SkillId.TIAN_XIA_WU_SHUANG == act.skillId then
                player = BattleCls.CPlayerTianXiaWuShuang.new()
            elseif BattleConstants.SkillId.FENG_JUAN_CAN_YUN == act.skillId then
                player = BattleCls.CPlayerFengJuanCanYun.new()
            elseif BattleConstants.SkillId.HUANG_TIAN_ZHEN_NU == act.skillId then
                player = BattleCls.CPlayerHuangTianZhenNu.new()
            elseif BattleConstants.SkillId.LUO_CHA_DUAN_HUN == act.skillId then
                player = BattleCls.CPlayerLuoChaDuanHun.new()
            elseif BattleConstants.SkillId.AO_XIAO_SI_FANG == act.skillId then
                player = BattleCls.CPlayerAoXiaoSiFang.new()
            elseif BattleConstants.SkillId.BAI_ZHAN_XIONG_SHI == act.skillId then
                player = BattleCls.CPlayerBaiZhanXiongShi.new()
            elseif BattleConstants.SkillId.YUN_TAI_SHEN_JIANG == act.skillId then
                player = BattleCls.CPlayerYunTaiShenJiang.new()
            elseif BattleConstants.SkillId.PO_SUI_XU_KONG == act.skillId then
                player = BattleCls.CPlayerPoSuiXuKong.new()
            elseif BattleConstants.SkillId.TAI_JI_ZHEN_YAN == act.skillId then
                player = BattleCls.CPlayerHaiXiaoFengJuan.new()
            elseif BattleConstants.SkillId.QIAO_SHAN_ZHEN_HU == act.skillId then
                local hasEvolved, buffCmd = troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.EVOLVATION)
                if hasEvolved then
                    if buffCmd.level >= 2 then
                        player = BattleCls.CPlayerQiaoShanZhenHuEvolvation2.new()
                    else
                        player = BattleCls.CPlayerQiaoShanZhenHuEvolvation1.new()
                    end
                else
                    player = BattleCls.CPlayerQiaoShanZhenHuEvolvation1.new()
                end
            elseif BattleConstants.SkillId.FENG_CHI_DIAN_CHE == act.skillId then
                player = BattleCls.CPlayerFengChiDianChe.new()
            elseif BattleConstants.SkillId.NI_WO_ZHE_SI == act.skillId then
                player = BattleCls.CPlayerNiWoZheSi.new()
            elseif BattleConstants.SkillId.TIAN_JING_DI_DONG == act.skillId or BattleConstants.SkillId.TIAN_JING_DI_DONG1 == act.skillId then
                player = BattleCls.CPlayerTianJingDiDong.new()
            elseif BattleConstants.SkillId.HU_FENG_HUAN_YU == act.skillId then
                player = BattleCls.CPlayerHuFengHuanYu.new()
            elseif BattleConstants.SkillId.HUO_LONG_JIANG_SHI == act.skillId then
                player = BattleCls.CPlayerHuoLongJiangShi.new()
            elseif BattleConstants.SkillId.BA_WANG_HU_HOU_2 == act.skillId then
                player = BattleCls.CPlayerBaWangHuHou2.new()
            -- elseif BattleConstants.SkillId.HUA_RONG_YUE_MAO == act.skillId then
            --     player = BattleCls.CPlayerHuaRongYueMao.new()
            elseif BattleConstants.SkillId.XING_RI_JIAN_LAO == act.skillId then
                player = BattleCls.CPlayerXingRiJianLao.new()
            else
                player = BattleCls.CPlayerCommonSkill.new()
            end

        elseif BattleConstants.SkillType.CHARIOT == act.skillType then
            if BattleConstants.SkillId.HUO_LONG_CHU_SHUI == act.skillId or BattleConstants.SkillId.HUO_LONG_CHU_SHUI2 == act.skillId then
                player = BattleCls.CPlayerHuoLongChuShui.new()
            elseif BattleConstants.SkillId.LIE_YAN_LIU_XING == act.skillId or BattleConstants.SkillId.LIE_YAN_LIU_XING2 == act.skillId then
                player = BattleCls.CPlayerLieHuoLiuXing.new()
            elseif BattleConstants.SkillId.LIE_YAN_DI_YU == act.skillId or BattleConstants.SkillId.LIE_YAN_DI_YU2 == act.skillId then
                player = BattleCls.CPlayerLieYanDiYu.new()
            elseif BattleConstants.SkillId.LIAN_NU_KUANG_XIAO == act.skillId or BattleConstants.SkillId.LIAN_NU_KUANG_XIAO2 == act.skillId then
                player = BattleCls.CPlayerLianNuKuangXiao.new()
            elseif BattleConstants.SkillId.XUAN_JIA_ZHAN_LANG == act.skillId or BattleConstants.SkillId.XUAN_JIA_ZHAN_LANG2 == act.skillId then
                player = BattleCls.CPlayerHuoLongChuShui.new()
            elseif BattleConstants.SkillId.YAN_QI_XI_GU == act.skillId or BattleConstants.SkillId.YAN_QI_XI_GU2 == act.skillId then
                player = BattleCls.CPlayerYanQiXiGu.new()
            else
                if not troop.isRangeTroop then
                    player = BattleCls.CPlayerChariotSeparatingSkill.new()
                else
                    player = BattleCls.CPlayerCommonSkill.new()
                end
            end

        elseif BattleConstants.SkillType.SOLO == act.skillType then
            player = BattleCls.CPlayerSoloWinSkill.new()
        end

    elseif BattleConstants.ActType.SP == act.type then
        player = BattleCls.CPlayerSP.new()

    elseif BattleConstants.ActType.HURT == act.type then
        player = BattleCls.CPlayerHurt.new()

    elseif BattleConstants.ActType.RECOVER == act.type then
        player = BattleCls.CPlayerRecover.new()

    elseif BattleConstants.ActType.MODIFY_HP_MAX == act.type then
        player = BattleCls.CPlayerModifyHPMax.new()

    elseif BattleConstants.ActType.HIT_BACK == act.type then
        player = BattleCls.CPlayerHitBack.new()

    elseif BattleConstants.ActType.DODGE == act.type then
        player = BattleCls.CPlayerDodge.new()

    elseif BattleConstants.ActType.EVADE == act.type then
        player = BattleCls.CPlayerEvade.new()

    elseif BattleConstants.ActType.GEM_DAMAGE == act.type then
        player = BattleCls.CPlayerGemDamage.new()

    elseif BattleConstants.ActType.MISS == act.type then
        player = BattleCls.CPlayerMiss.new()

    elseif BattleConstants.ActType.DIE == act.type then
        player = BattleCls.CPlayerDie.new()

    elseif BattleConstants.ActType.ADD_BUFF == act.type then
        player = BattleCls.CPlayerAddBuff.new()

    elseif BattleConstants.ActType.REMOVE_BUFF == act.type then
        player = BattleCls.CPlayerRemoveBuff.new()

    elseif BattleConstants.ActType.MODIFY_BUFF == act.type then
        player = BattleCls.CPlayerModifyBuff.new()

    elseif BattleConstants.ActType.SOLO == act.type then
        player = BattleCls.CPlayerSolo.new()

    elseif BattleConstants.ActType.BATTLE_START == act.type then
        player = BattleCls.CPlayerBattleStart.new()

    elseif BattleConstants.ActType.BATTLE_NEXT == act.type then
        player = BattleCls.CPlayerBattleNext.new()

    elseif BattleConstants.ActType.BATTLE_END == act.type then
        player = BattleCls.CPlayerBattleEnd.new()

    elseif BattleConstants.ActType.SECTION_START == act.type then
        player = BattleCls.CPlayerSectionStart.new()

    elseif BattleConstants.ActType.SECTION_NEXT == act.type then
        player = BattleCls.CPlayerSectionNext.new()

    elseif BattleConstants.ActType.BUFF_TIME == act.type then
        player = BattleCls.CPlayerBuffTime.new()

    elseif BattleConstants.ActType.MAX_ROUND == act.type then
        player = BattleCls.CPlayerMaxRound.new()

    elseif BattleConstants.ActType.ULTIMATE_SKILL_READY == act.type then
        player = BattleCls.CPlayerUltSkillReady.new()

    elseif BattleConstants.ActType.ULITMATE_SKILL_END == act.type then
        player = BattleCls.CPlayerUltSkillEnd.new()

    elseif BattleConstants.ActType.GUIDE == act.type then
        player = BattleCls.CPlayerGuide.new()

    elseif BattleConstants.ActType.OCCUPY_CD == act.type then
        player = BattleCls.CPlayerOccupyCD.new()

    elseif BattleConstants.ActType.STOLEN == act.type then
        player = BattleCls.CPlayerStolen.new()

    elseif BattleConstants.ActType.LINK == act.type then
        if BattleConstants.BuffCmdLinkingType.DAMAGE_TRANSFER == act.linkType then
            player = BattleCls.CPlayerLinkDamageTransfer.new()
        elseif BattleConstants.BuffCmdLinkingType.SP_TRANSFER == act.linkType then
            player = BattleCls.CPlayerLinkSPTransfer.new()
        end
    
    elseif BattleConstants.ActType.SP_SEAL == act.type then
        player = BattleCls.CPlayerSPSeal.new()
    
    elseif BattleConstants.ActType.SHIFT_LOC == act.type then
        player = BattleCls.CPlayerShiftLoc.new()
    
    elseif BattleConstants.ActType.EIGHT_DIAGRAMS == act.type then
        local troop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(act.srcTroop):GetData()
        local hasEvolved, buffCmd = troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.EVOLVATION)
        if hasEvolved then
            if 7 == buffCmd.level then
                player = BattleCls.CPlayerBuffEightDiagramsEvolvation8.new()
            else
                player = BattleCls.CPlayerBuffEightDiagrams.new()
            end
        else
            player = BattleCls.CPlayerBuffEightDiagrams.new()
        end
    end

    assert(nil ~= player, act.type)

    return player
end