class Weapon_HVCLightningGun_Main extends BallisticWeapon;

//=============================================================================
// HEAT SYSTEM
//=============================================================================

var float HeatLevel;

var() float MaxHeatLevel;
var() float PassiveCoolingRate;
var() float VentCoolingRate;
var bool bVentInputHeld;
var bool bVentADSLocked;
var bool bVentStartPending;
var float PassiveCoolingDelayTimer;
var() float PassiveCoolingDelay;
var() float HeatPerSecond;

var Actor Arc1;
var Actor Arc2;
var Actor Arc3;

var Actor ClawSpark1;
var Actor ClawSpark2;
var Actor ClawSpark3;

var float ClawAlpha;
var float RotorSpin;

var bool bArcsEnabled;
var Actor ChargeSpiral;

var() BUtil.FullSound LeverUpSound;
var() BUtil.FullSound LeverDownSound;
var() BUtil.FullSound LeverPushSound;
var() BUtil.FullSound LeverPullSound;

var bool bClawBatteryWasCharging;
var bool bClawBatteryReturning;
var float ClawBatteryStartAlpha;
var float ArcChargeAlpha;
var bool bArcWasCharging;
var bool bArcColorReturning;


//=============================================================================
// BATTERY CHARGE SOUND
//=============================================================================

var() sound BatteryChargeLoopSound;
var() BUtil.FullSound BatteryDischargeSound;
var() float BatteryChargeMinPitch;
var() float BatteryChargeMaxPitch;
var sound PreviousBatteryAmbientSound;
var byte PreviousBatterySoundVolume;
var byte PreviousBatterySoundPitch;
var bool bBatteryChargeSoundActive;


//=============================================================================
// BATTERY CHARGE SYSTEM
//=============================================================================

var float BatteryCharge;
var float BatteryChargeTimer;
var() float BatteryChargeInterval;
var() float BatteryChargePerInterval;
var() float BatteryAmmoInterval;
var() float BatteryHeatPerSecond;
var() float BatteryUnderwaterHeatPerSecond;
var bool bBatteryCharging;
var float BatteryAmmoTimer;
var bool bBatteryDischarging;
var float BatteryDischargeDamage;
var bool bBatteryAutoDischarged;
var bool bBatteryDischargeFired;

var bool bPrimaryWaterDischarged;
var bool bBatteryWaterDischarged;


//=============================================================================
// LIGHTNING TRACKING
//=============================================================================

var Weapon_HVCLightningGun_Attachment HVCAttachment;

var bool bOverheatDamagePending;
var() int OverheatSelfDamage;
var() BUtil.FullSound OverheatSound;
var() sound IdleAmbientSound;
var() sound VentCoolantSound;
var bool bHVCWeaponActive;
var bool bHVCFireEndPending;


simulated function UpdateIdleAmbientSound()
{
    if (!bHVCWeaponActive || Instigator == None)
        return;

    if (AmbientSound != IdleAmbientSound)
        AmbientSound = IdleAmbientSound;
}

//=============================================================================
// HEAT SYSTEM
//=============================================================================

simulated function AddHeat(float Amount)
{
    local float PreviousHeatLevel;

    PreviousHeatLevel = HeatLevel;

    HeatLevel = FMin(HeatLevel + Amount, MaxHeatLevel);

    // Only trigger once when crossing the maximum heat threshold.
    if (PreviousHeatLevel < MaxHeatLevel && HeatLevel >= MaxHeatLevel)
        bOverheatDamagePending = True;

    // Reset the passive cooling delay whenever another shot is fired.
    PassiveCoolingDelayTimer = PassiveCoolingDelay;
}

function ApplyOverheatDamage()
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Role != ROLE_Authority)
        return;

    if (!bOverheatDamagePending)
        return;

    // Consume the pending damage so it cannot trigger twice.
    bOverheatDamagePending = False;

    if (Instigator == None || Instigator.Health <= 0)
        return;

    // Play the electrical overheat sound.
    class'BUtil'.static.PlayFullSound(self, OverheatSound, true);

    // Request the red screen overlay through the core PRI.
    BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (BWPRI != None)
        BWPRI.RequestHVCOverheatOverlay();

    // Apply self-damage.
	Instigator.TakeDamage(
		OverheatSelfDamage,
		None,
		Instigator.Location,
		vect(0,0,0),
		class'BW_WD004_KF.Weapon_HVCLightningGun_OverheatDamageType'
	);
}

simulated function bool HasLightningAmmo()
{
    return MagAmmoRemaining > 0;
}

simulated function UpdateHeat(float DT)
{
    if (HeatLevel <= 0)
    {
        // Standalone: automatically finish venting at zero heat.
        if (bVentInputHeld && !IsBWMutActive())
            StopVenting();

        return;
    }

    // Active venting always cools immediately.
    if (bIsVenting)
    {
        HeatLevel = FMax(HeatLevel - VentCoolingRate * DT, 0);

        // Automatically finish standalone venting at zero heat.
        if (HeatLevel <= 0 && !IsBWMutActive())
            StopVenting();

        return;
    }

    // Wait before allowing passive cooling.
    if (PassiveCoolingDelayTimer > 0)
    {
        PassiveCoolingDelayTimer = FMax(PassiveCoolingDelayTimer - DT, 0);
        return;
    }

    // Passive cooling.
    HeatLevel = FMax(HeatLevel - PassiveCoolingRate * DT, 0);
}

simulated function float ChargeBar()
{
    return HeatLevel / MaxHeatLevel;
}

simulated event WeaponTick(float DT)
{
    Super.WeaponTick(DT);
	
	// Reset water-discharge guards after leaving the water.
	if (Instigator == None ||
		Instigator.PhysicsVolume == None ||
		!Instigator.PhysicsVolume.bWaterVolume)
	{
		bPrimaryWaterDischarged = False;
		bBatteryWaterDischarged = False;
	}

    // Keep the HVC magazine synchronised with its ammunition inventory.
    if (Role == ROLE_Authority && Ammo[0] != None)
    {
        MagAmmoRemaining = Min(Ammo[0].AmmoAmount, MagCapacity);
    }

    // Ensure the persistent first-person flash is removed when firing ends.
    if (FireMode[0] != None && !FireMode[0].bIsFiring)
        Weapon_HVCLightningGun_PrimaryFire(FireMode[0]).StopHVCFlash();

    // Battery charging takes priority over passive cooling.
    if (!bIsVenting && bBatteryCharging)
    {
        UpdateBatteryCharge(DT);
		UpdateBatteryChargeSound();
    }
    // Build heat continuously while primary fire is active.
    else if (!bIsVenting &&
        FireMode[0] != None &&
        FireMode[0].bIsFiring &&
        HeatLevel < MaxHeatLevel)
    {
        AddHeat(HeatPerSecond * DT);

	if (bOverheatDamagePending)
		ApplyOverheatDamage();
    }
    else
    {
        UpdateHeat(DT);
    }

    // Stop all lightning effects when primary ammunition is depleted or the weapon overheats.
    if (HasLightningAmmo() == False || HeatLevel >= MaxHeatLevel)
        StopLightningEffects();

    // Animate the claw assembly for the locally controlled player.
    if (Instigator != None && Instigator.IsLocallyControlled())
    {
        if (bBatteryCharging)
        {
            // Remember the claw position when secondary charging begins.
            if (!bClawBatteryWasCharging)
                ClawBatteryStartAlpha = ClawAlpha;

            bClawBatteryWasCharging = True;
            bClawBatteryReturning = False;

            // Smoothly interpolate between battery charge increments.
            if (BatteryCharge < 100 && BatteryChargeInterval > 0)
            {
                ClawAlpha = FClamp(
                    ClawBatteryStartAlpha +
                    (1.0 - ClawBatteryStartAlpha) *
                    ((BatteryCharge +
                    (BatteryChargeTimer / BatteryChargeInterval) * BatteryChargePerInterval) / 100.0),
                    0.0,
                    1.0
                );
            }
            else
            {
                ClawAlpha = FClamp(
                    ClawBatteryStartAlpha +
                    (1.0 - ClawBatteryStartAlpha) * (BatteryCharge / 100.0),
                    0.0,
                    1.0
                );
            }
        }
        else
        {
            // Detect the end of secondary battery charging.
            if (bClawBatteryWasCharging)
            {
                bClawBatteryWasCharging = False;
                bClawBatteryReturning = True;
            }

            if (HasActiveZapTargets())
            {
                // Preserve original primary-fire claw opening.
                bClawBatteryReturning = False;
                ClawAlpha = FClamp(ClawAlpha + DT, 0.0, 1.0);
            }
            else if (bClawBatteryReturning)
            {
                // Return from secondary charging over one second.
                ClawAlpha = FMax(ClawAlpha - DT, 0.0);

                if (ClawAlpha <= 0)
                    bClawBatteryReturning = False;
            }
            else
            {
                // Preserve original primary-fire claw closing.
                ClawAlpha = FClamp(ClawAlpha - DT / 3, 0.0, 1.0);
            }
        }

        SetBoneRotation('Claw1', rot(-8192,0,0), 0, ClawAlpha);
        SetBoneRotation('Claw2', rot(-8192,0,0), 0, ClawAlpha);
        SetBoneRotation('Claw3', rot(-8192,0,0), 0, ClawAlpha);
        SetBoneRotation('Claw1B', rot(-8192,0,0), 0, ClawAlpha);
        SetBoneRotation('Claw2B', rot(-8192,0,0), 0, ClawAlpha);
        SetBoneRotation('Claw3B', rot(-8192,0,0), 0, ClawAlpha);

        // Keep the claw-tip electrical effects aimed forward.
        UpdateClawSparks();

        // Rotate the Spinner continuously when ammunition is available.
        if (Level.DetailMode > DM_Low && HasLightningAmmo())
        {
            RotorSpin += DT * (65536 + 65536 * ClawAlpha);
            SetBoneRotation('Spinner', rot(0,0,1) * RotorSpin, 0, 1.0);
        }
    }

    // Remove claw-tip sparks when no active targets remain.
    if (!HasActiveZapTargets())
        KillClawSparks();

    // Update battery charge colour independently of arc visibility.
    if (bBatteryCharging)
    {
        bArcWasCharging = True;
        bArcColorReturning = False;

        if (BatteryCharge < 100 && BatteryChargeInterval > 0)
        {
            ArcChargeAlpha = FClamp(
                (BatteryCharge +
                (BatteryChargeTimer / BatteryChargeInterval) * BatteryChargePerInterval) / 100.0,
                0.0,
                1.0
            );
        }
        else
        {
            ArcChargeAlpha = FClamp(BatteryCharge / 100.0, 0.0, 1.0);
        }
    }
    else
    {
        // Begin the one-second colour transition after firing.
        if (bArcWasCharging)
        {
            bArcWasCharging = False;
            bArcColorReturning = True;
        }

        if (bArcColorReturning)
        {
            ArcChargeAlpha = FMax(ArcChargeAlpha - DT, 0.0);

            if (ArcChargeAlpha <= 0)
                bArcColorReturning = False;
        }
    }

    // Manage decorative arc visibility separately.
    if (!HasLightningAmmo())
    {
        KillArcs();
    }
    else if (bArcsEnabled && Level.DetailMode > DM_Low)
    {
        if (Arc1 == None || Arc2 == None || Arc3 == None)
            InitArcs();

        if (Arc1 != None)
            Weapon_HVCLightningGun_SideArc(Arc1).SetColorShift(ArcChargeAlpha);

        if (Arc2 != None)
            Weapon_HVCLightningGun_TopArc(Arc2).SetColorShift(ArcChargeAlpha);

        if (Arc3 != None)
            Weapon_HVCLightningGun_TopArc(Arc3).SetColorShift(ArcChargeAlpha);
    }

    HUDWeaponHeatValue = int(HeatLevel);
}

simulated function UpdateMagCapacity(PlayerReplicationInfo PRI)
{
    if (KFPlayerReplicationInfo(PRI) != None &&
        KFPlayerReplicationInfo(PRI).ClientVeteranSkill != None)
    {
        MagCapacity = default.MagCapacity * 10 *
            KFPlayerReplicationInfo(PRI).ClientVeteranSkill.Static.GetMagCapacityMod(
                KFPlayerReplicationInfo(PRI), self);
    }
    else
    {
        MagCapacity = default.MagCapacity * 10;
    }
}

simulated function float GetHUDCharge()
{
    return ChargeBar();
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    Super.BringUp(PrevWeapon);

    bHVCWeaponActive = True;
	AmbientSound = IdleAmbientSound;
	
    bArcsEnabled = True;

    if (HasLightningAmmo() && Level.DetailMode > DM_Low)
        InitArcs();
}

//=============================================================================
// FIRST-PERSON VISUAL EFFECTS
//=============================================================================

simulated function InitArcs()
{
    if (Level.DetailMode <= DM_Low)
        return;

    if (Arc1 == None)
        class'BUtil'.static.InitMuzzleFlash(
            Arc1,
            class'BW_WD004_KF.Weapon_HVCLightningGun_SideArc',
            DrawScale,
            self,
            'SparkGap1'
        );

    if (Arc2 == None)
        class'BUtil'.static.InitMuzzleFlash(
            Arc2,
            class'BW_WD004_KF.Weapon_HVCLightningGun_TopArc',
            DrawScale,
            self,
            'SparkGap2'
        );

    if (Arc3 == None)
        class'BUtil'.static.InitMuzzleFlash(
            Arc3,
            class'BW_WD004_KF.Weapon_HVCLightningGun_TopArc',
            DrawScale,
            self,
            'SparkGap3'
        );
}

simulated function KillArcs()
{
    if (Arc1 != None)
    {
        Arc1.Destroy();
        Arc1 = None;
    }

    if (Arc2 != None)
    {
        Arc2.Destroy();
        Arc2 = None;
    }

    if (Arc3 != None)
    {
        Arc3.Destroy();
        Arc3 = None;
    }
}

simulated function InitClawSparks()
{
    if (Level.DetailMode <= DM_High)
        return;

    if (ClawSpark1 == None)
        class'BUtil'.static.InitMuzzleFlash(ClawSpark1, class'BW_WD004_KF.Weapon_HVCLightningGun_ClawArc', DrawScale, self, 'ClawBone1');

    if (ClawSpark2 == None)
        class'BUtil'.static.InitMuzzleFlash(ClawSpark2, class'BW_WD004_KF.Weapon_HVCLightningGun_ClawArc', DrawScale, self, 'ClawBone2');

    if (ClawSpark3 == None)
        class'BUtil'.static.InitMuzzleFlash(ClawSpark3, class'BW_WD004_KF.Weapon_HVCLightningGun_ClawArc', DrawScale, self, 'ClawBone3');
}

simulated function KillClawSparks()
{
    if (ClawSpark1 != None)
    {
        Emitter(ClawSpark1).Kill();
        ClawSpark1 = None;
    }

    if (ClawSpark2 != None)
    {
        Emitter(ClawSpark2).Kill();
        ClawSpark2 = None;
    }

    if (ClawSpark3 != None)
    {
        Emitter(ClawSpark3).Kill();
        ClawSpark3 = None;
    }
}

simulated function UpdateClawSparks()
{
    local vector End;
    local rotator Aim;

    if (ClawSpark1 == None || Instigator == None)
        return;

    Aim = Instigator.GetViewRotation();
    End = GetBoneCoords('tip').Origin + vector(Aim) * 96;

    BeamEmitter(Emitter(ClawSpark1).Emitters[0]).BeamEndPoints[0].Offset =
        class'BallisticEmitter'.static.VtoRV(End, End);

    if (ClawSpark2 != None)
        BeamEmitter(Emitter(ClawSpark2).Emitters[0]).BeamEndPoints[0].Offset =
            BeamEmitter(Emitter(ClawSpark1).Emitters[0]).BeamEndPoints[0].Offset;

    if (ClawSpark3 != None)
        BeamEmitter(Emitter(ClawSpark3).Emitters[0]).BeamEndPoints[0].Offset =
            BeamEmitter(Emitter(ClawSpark1).Emitters[0]).BeamEndPoints[0].Offset;
}


//=============================================================================
// BATTERY CHARGE SPIRAL
//=============================================================================

simulated function InitChargeSpiral()
{
    if (Level.DetailMode <= DM_Low || ChargeSpiral != None)
        return;

    class'BUtil'.static.InitMuzzleFlash(
        ChargeSpiral,
        class'BW_WD004_KF.Weapon_HVCLightningGun_RedSpiral',
        DrawScale,
        self,
        'Spinner'
    );
}

simulated function KillChargeSpiral()
{
    if (ChargeSpiral != None)
    {
        Emitter(ChargeSpiral).Kill();
        ChargeSpiral = None;
    }
}


//=============================================================================
// BATTERY CHARGE
//=============================================================================

simulated function UpdateBatteryHUD()
{
    HUDWeaponBatteryValue = int(BatteryCharge);
}

simulated function ResetBatteryCharge()
{
    BatteryCharge = 0;
    BatteryChargeTimer = 0;
    UpdateBatteryHUD();
}

simulated function bool DoWaterDischarge()
{
    local Actor Victim;
    local float AmmoFactor;
    local float Dist;
    local vector Dir;
    local PhysicsVolume WaterVolume;

    if (Instigator == None || Instigator.PhysicsVolume == None)
        return false;

    WaterVolume = Instigator.PhysicsVolume;

    if (!WaterVolume.bWaterVolume)
        return false;

    if (Role != ROLE_Authority)
        return true;

    if (MagAmmoRemaining <= 0)
        return false;

    // Scale discharge damage according to the ammunition remaining.
    AmmoFactor = FMin(1.0, float(MagAmmoRemaining) / 100.0);

    // Consume all remaining ammunition.
    ConsumeAmmo(0, AmmoAmount(0));
    MagAmmoRemaining = 0;

    // Trigger the replicated water discharge effect and sound.
    CacheHVCAttachment();

    if (HVCAttachment != None)
        HVCAttachment.DoWaterDischarge();

    // Damage actors touching the same water volume.
    foreach WaterVolume.TouchingActors(class'Actor', Victim)
    {
        if (Victim == None || !Victim.bCanBeDamaged || Victim.bStatic)
            continue;

        Dir = Victim.Location - Instigator.Location;
        Dist = VSize(Dir);
        Dir = Normal(Dir);

        if (Dist > 2000)
            continue;

        if (Victim == Instigator)
        {
            class'BallisticDamageType'.static.GenericHurt(
                Victim,
                AmmoFactor * 250,
                Instigator,
                Victim.Location,
                vect(0,0,0),
                class'BW_WD004_KF.Weapon_HVCLightningGun_DamageType'
            );
        }
        else
        {
            class'BallisticDamageType'.static.GenericHurt(
                Victim,
                AmmoFactor * 250 * FMax(0.04, 1.0 - Dist / 2000),
                Instigator,
                Victim.Location + Dir * -24,
                Dir * 20000,
                class'BW_WD004_KF.Weapon_HVCLightningGun_DamageType'
            );
        }
    }

    return true;
}


//=============================================================================
// BATTERY CHARGING
//=============================================================================

simulated function BeginBatteryCharge()
{
    if (bBatteryCharging || !HasLightningAmmo() || HeatLevel >= MaxHeatLevel)
        return;

    bBatteryDischarging = False;
    BatteryDischargeDamage = 0;

	bBatteryDischargeFired = False;
	bBatteryWaterDischarged = False;
    ResetBatteryCharge();
    BatteryChargeTimer = 0;
    BatteryAmmoTimer = 0;
    bBatteryCharging = True;
	StartBatteryChargeSound();
}

simulated function EndBatteryCharge()
{
    if (!bBatteryCharging)
        return;
		
	if (bBatteryWaterDischarged)
	{
		bBatteryCharging = False;
		StopBatteryChargeSound();
		BatteryChargeTimer = 0;
		BatteryAmmoTimer = 0;
		KillChargeSpiral();
		ResetBatteryCharge();
		bBatteryDischarging = False;
		return;
	}

    bBatteryCharging = False;
	StopBatteryChargeSound();
    BatteryChargeTimer = 0;
    BatteryAmmoTimer = 0;

    KillChargeSpiral();

    if (BatteryCharge > 0)
        DischargeBattery();
    else
    {
        ResetBatteryCharge();
        bBatteryDischarging = False;
    }
}

simulated function UpdateBatteryCharge(float DT)
{
    local float ChargeHeatRate;

    if (!bBatteryCharging)
        return;

    if (Instigator == None)
	{
		EndBatteryCharge();
		return;
	}
	
	// Immediately discharge if battery charging takes place underwater.
	if (Instigator.PhysicsVolume != None &&
		Instigator.PhysicsVolume.bWaterVolume)
	{
		if (!bBatteryWaterDischarged)
		{
			bBatteryWaterDischarged = True;

			DoWaterDischarge();

			// Cancel the normal battery discharge.
			bBatteryCharging = False;
			bBatteryDischarging = False;
			bBatteryDischargeFired = True;
			BatteryDischargeDamage = 0;

			BatteryChargeTimer = 0;
			BatteryAmmoTimer = 0;

			ResetBatteryCharge();
			StopBatteryChargeSound();
			KillChargeSpiral();

			// Stop the secondary fire input.
			ServerStopFire(1);
		}

		return;
	}

	if (!HasLightningAmmo())
	{
		EndBatteryCharge();
		FireBatteryDischarge();
		return;
	}

    // Consume ammunition only while the battery is below full charge.
	if (BatteryCharge < 100)
	{
		BatteryAmmoTimer += DT;

		while (BatteryAmmoTimer >= BatteryAmmoInterval && BatteryCharge < 100)
		{
			BatteryAmmoTimer -= BatteryAmmoInterval;

			if (Role == ROLE_Authority && !ConsumeAmmo(0, 1))
			{
				bBatteryCharging = False;
				return;
			}
		}
	}
	else
	{
		BatteryAmmoTimer = 0;
	}

    // Charge the battery by 4% every 0.2 seconds.
    if (BatteryCharge < 100)
    {
        BatteryChargeTimer += DT;

        while (BatteryChargeTimer >= BatteryChargeInterval && BatteryCharge < 100)
        {
            BatteryChargeTimer -= BatteryChargeInterval;
            BatteryCharge = FMin(BatteryCharge + BatteryChargePerInterval, 100);
            UpdateBatteryHUD();
        }
    }

    // Charging generates heat continuously.
    ChargeHeatRate = BatteryHeatPerSecond;

    if (Instigator.PhysicsVolume != None && Instigator.PhysicsVolume.bWaterVolume)
        ChargeHeatRate = BatteryUnderwaterHeatPerSecond;

    AddHeat(ChargeHeatRate * DT);

	if (bOverheatDamagePending)
		ApplyOverheatDamage();

    // Automatically discharge and fire when overheated.
	if (HeatLevel >= MaxHeatLevel)
	{
		bBatteryAutoDischarged = True;
		EndBatteryCharge();
		ServerStopFire(1);
	}
}

simulated function DischargeBattery()
{
    if (bBatteryDischarging)
        return;

    if (bBatteryCharging)
    {
        bBatteryCharging = False;
        BatteryChargeTimer = 0;
        BatteryAmmoTimer = 0;
    }

    KillChargeSpiral();

    // Calculate damage from the current battery charge.
    BatteryDischargeDamage = 200.0 * (BatteryCharge / 100.0);

    // Pass the charge level to the third-person attachment.
    CacheHVCAttachment();

    if (HVCAttachment != None)
        HVCAttachment.SetChargePower(BatteryDischargeDamage);

    bBatteryDischarging = True;

    ResetBatteryCharge();
}

//=============================================================================
// LIGHTNING TRACKING INTERFACE
//=============================================================================

simulated function CacheHVCAttachment()
{
    if (HVCAttachment == None)
        HVCAttachment = Weapon_HVCLightningGun_Attachment(ThirdPersonActor);
}

simulated function SetTargetZap(array<Actor> Ts, array<vector> Vs)
{
    CacheHVCAttachment();

    if (HVCAttachment != None)
        HVCAttachment.SetTargetZap(Ts, Vs);

    InitClawSparks();
}

simulated function SetFreeZap()
{
    CacheHVCAttachment();

    if (HVCAttachment != None)
        HVCAttachment.SetFreeZap();
}

simulated function KillTargetZap()
{
    CacheHVCAttachment();

    if (HVCAttachment != None)
        HVCAttachment.KillZap();

    KillClawSparks();
}

simulated function StopLightningEffects()
{
    CacheHVCAttachment();

    if (HVCAttachment != None)
    {
        HVCAttachment.KillZap();
        HVCAttachment.StopHVCFlash();
    }

    if (FireMode[0] != None)
        Weapon_HVCLightningGun_PrimaryFire(FireMode[0]).StopHVCFlash();

    KillClawSparks();
}

//=============================================================================
// VENTING INTERFACE
//=============================================================================

simulated function bool CanVent()
{
    if (FireMode[0] != None && FireMode[0].bIsFiring)
        return false;

    if (FireMode[1] != None && FireMode[1].bIsFiring)
        return false;

    if (MeleeState == MS_Held ||
        MeleeState == MS_Pending ||
        MeleeState == MS_Strike ||
        MeleeState == MS_StrikePending)
        return false;

    return true;
}

exec function ReloadMeNow()
{
    // BWMut handles R through BW_WelderUseInteraction.
    if (IsBWMutActive())
        return;

    if (bVentADSLocked)
    {
        if (bVentInputHeld)
            StopVenting();

        return;
    }

    if (HeatLevel <= 0)
        return;

    StartVenting();
}

simulated function bool IsBWMutActive()
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Instigator == None)
        return false;

    BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    return BWPRI != None && BWPRI.bBWMutActive;
}

simulated function StartVenting()
{
    if (bVentInputHeld)
        return;

    if (!CanVent())
        return;

	bOverheatDamagePending = False;

    bVentInputHeld = true;
    bVentADSLocked = true;
    bVentStartPending = true;

    if (bAimingRifle)
        PerformZoom(false);

    PlayAnim('ReloadStart', 1.0, 0.0);
}

simulated function StopVenting()
{
    if (!bVentInputHeld)
        return;

    bVentInputHeld = false;

    // Let ReloadStart finish before transitioning to ReloadEnd.
    if (bVentStartPending)
        return;

    PlayAnim('ReloadEnd', 1.0, 0.0);
}

simulated function bool HasActiveZapTargets()
{
    local int i;
    local Weapon_HVCLightningGun_TrackingZap TZ;

    CacheHVCAttachment();

    if (HVCAttachment == None || HVCAttachment.TargetZap == None)
        return false;

    TZ = HVCAttachment.TargetZap;

    if (TZ == None)
        return false;

    for (i = 0; i < TZ.Targets.Length; i++)
    {
        if (TZ.Targets[i].bActive)
            return true;
    }

    return false;
}

simulated function bool PutDown()
{
    if (!Super.PutDown())
        return false;
		
	StopBatteryChargeSound();
	bHVCWeaponActive = False;
	AmbientSound = None;

    // Clean up first-person effects.
    if (FireMode[0] != None)
        Weapon_HVCLightningGun_PrimaryFire(FireMode[0]).StopHVCFlash();

    KillClawSparks();
    KillArcs();
    KillChargeSpiral();

    // Clean up the lightning beams.
    KillTargetZap();

    // Cancel any active vent sequence when switching weapons.
    if (bVentInputHeld || bVentADSLocked)
    {
        bVentInputHeld = false;
        bVentADSLocked = false;
        bVentStartPending = false;
        bIsVenting = false;
    }

    return true;
}

simulated function bool StartFire(int Mode)
{
    local bool bStarted;

    if (bVentADSLocked)
    {
        if (IsBWMutActive())
            return false;

        if (bVentInputHeld)
            StopVenting();

        return false;
    }

    // Secondary fire is unavailable while the weapon is overheated.
    if (Mode == 1 && HeatLevel >= MaxHeatLevel)
        return false;

    bStarted = Super.StartFire(Mode);

    if (bStarted && Mode == 1)
        BeginBatteryCharge();

    return bStarted;
}

simulated function FireBatteryDischarge()
{
    local Weapon_HVCLightningGun_SecondaryFire SF;

    SF = Weapon_HVCLightningGun_SecondaryFire(FireMode[1]);

    log("HVC EMPTY DISCHARGE: SF="$SF$" DISCHARGING="$bBatteryDischarging$" DAMAGE="$BatteryDischargeDamage);

    if (SF == None || !bBatteryDischarging)
        return;

    SF.ModeDoFire();
}

simulated function HandleVentInput(bool bPressed)
{
    if (IsBWMutActive())
    {
        if (bPressed)
            StartVenting();
        else
            StopVenting();

        return;
    }

    if (bPressed)
    {
        if (bVentInputHeld)
            StopVenting();
        else
            StartVenting();
    }
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;

    if (Channel == 0)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        if (AnimName == 'FireEnd')
        {
            bHVCFireEndPending = False;
            return;
        }

        if (AnimName == 'ReloadStart')
        {
            bVentStartPending = false;

            if (bVentInputHeld)
                PlayAnim('ReloadLoop', 1.0, 0.0);
            else
                PlayAnim('ReloadEnd', 1.0, 0.0);

            return;
        }

        if (AnimName == 'ReloadLoop')
        {
            if (bVentInputHeld)
                LoopAnim('ReloadLoop', 1.0, 0.0);
            else
                PlayAnim('ReloadEnd', 1.0, 0.0);

            return;
        }

        if (AnimName == 'ReloadEnd')
        {
            bVentADSLocked = false;
            PlayIdle();

            return;
        }
    }

    Super.AnimEnd(Channel);
}

simulated function ZoomIn(bool bAnimateTransition)
{
    if (bVentADSLocked)
        return;

    Super.ZoomIn(bAnimateTransition);
}

simulated exec function IronSightZoomIn()
{
    if (bVentADSLocked)
        return;

    Super.IronSightZoomIn();
}

simulated exec function ToggleIronSights()
{
    if (bVentADSLocked)
        return;

    Super.ToggleIronSights();
}

simulated function vector ConvertFOVs (vector InVec, float InFOV, float OutFOV, float Distance)
{
    local vector ViewLoc, Outvec, Dir, X, Y, Z;
    local rotator ViewRot;

    ViewLoc = Instigator.Location + Instigator.EyePosition();
    ViewRot = Instigator.GetViewRotation();

    Dir = InVec - ViewLoc;
    GetAxes(ViewRot, X, Y, Z);

    OutVec.X = Distance / tan(OutFOV * PI / 360);
    OutVec.Y = (Dir dot Y) * (Distance / tan(InFOV * PI / 360)) / (Dir dot X);
    OutVec.Z = (Dir dot Z) * (Distance / tan(InFOV * PI / 360)) / (Dir dot X);

    OutVec = OutVec >> ViewRot;

    return OutVec + ViewLoc;
}

simulated event RenderOverlays(Canvas C)
{
    local vector End, X, Y, Z;
    local Weapon_HVCLightningGun_TrackingZap TrackingZap;
    local PlayerController PC;

	if (ChargeSpiral != None)
        ChargeSpiral.SetRelativeRotation(rot(0,0,1) * RotorSpin);

    Super.RenderOverlays(C);

    if (Instigator == None || !Instigator.IsFirstPerson())
        return;

    PC = PlayerController(Instigator.Controller);

    if (PC == None || HVCAttachment == None)
        return;

    GetViewAxes(X, Y, Z);

    if (HVCAttachment.FreeZap != None)
    {
        HVCAttachment.FreeZap.SetLocation(
            ConvertFOVs(
                GetBoneCoords('tip').Origin,
                DisplayFOV,
                PC.FovAngle,
                96
            )
        );

        HVCAttachment.FreeZap.SetRotation(Instigator.GetViewRotation());

        End = X * 1000;

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset =
            class'BallisticEmitter'.static.VtoRV(End, End);

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset.X.Min -=
            500 * Abs(X.Z);

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset.X.Max +=
            500 * Abs(X.Z);

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Y.Min -=
            500 * Abs(X.X);

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Y.Max +=
            500 * Abs(X.X);

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Z.Min -=
            500 * (1 - Abs(X.Z));

        BeamEmitter(HVCAttachment.FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Z.Max +=
            500 * (1 - Abs(X.Z));

        BeamEmitter(HVCAttachment.FreeZap.Emitters[2]).BeamEndPoints[0].Offset =
            class'BallisticEmitter'.static.VtoRV(
                End + vect(100,100,100),
                End - vect(100,100,100)
            );

        C.DrawActor(HVCAttachment.FreeZap, false, false, PC.FovAngle);
    }

    TrackingZap = HVCAttachment.TargetZap;

    if (TrackingZap != None)
    {
        TrackingZap.bHidden = true;

        TrackingZap.SetLocation(
            ConvertFOVs(
                GetBoneCoords('tip').Origin,
                DisplayFOV,
                PC.FovAngle,
                96
            )
        );

        TrackingZap.UpdateTargets();

        C.DrawActor(TrackingZap, false, false, PC.FovAngle);
    }
}


//=============================================================================
// MELEE INPUT
//=============================================================================

exec simulated function MeleeHold()
{
    if (bVentADSLocked)
    {
        if (IsBWMutActive())
            return;

        if (bVentInputHeld)
            StopVenting();

        return;
    }

    Super.MeleeHold();
}

exec simulated function MeleeRelease()
{
    if (bVentADSLocked && IsBWMutActive())
        return;

    Super.MeleeRelease();
}


//=============================================================================
// BATTERY CHARGE SOUND
//=============================================================================

simulated function StartBatteryChargeSound()
{
    if (Instigator == None || bBatteryChargeSoundActive)
        return;

    // Preserve the player's existing ambient sound settings.
    PreviousBatteryAmbientSound = Instigator.AmbientSound;
    PreviousBatterySoundVolume = Instigator.SoundVolume;
    PreviousBatterySoundPitch = Instigator.SoundPitch;

    Instigator.AmbientSound = BatteryChargeLoopSound;
    Instigator.SoundVolume = 128;
    Instigator.SoundPitch = int(64.0 * BatteryChargeMinPitch);

    bBatteryChargeSoundActive = True;
}

simulated function UpdateBatteryChargeSound()
{
    local float PitchScale;

    if (!bBatteryChargeSoundActive || Instigator == None)
        return;

    PitchScale = BatteryChargeMinPitch
        + ((BatteryChargeMaxPitch - BatteryChargeMinPitch) * (BatteryCharge / 100.0));

    Instigator.SoundPitch = int(64.0 * PitchScale);
}

simulated function StopBatteryChargeSound()
{
    if (!bBatteryChargeSoundActive)
        return;

    if (Instigator != None)
    {
        Instigator.AmbientSound = PreviousBatteryAmbientSound;
        Instigator.SoundVolume = PreviousBatterySoundVolume;
        Instigator.SoundPitch = PreviousBatterySoundPitch;
    }

    bBatteryChargeSoundActive = False;
}


//=============================================================================
// VENTING NOTIFIERS
//=============================================================================

simulated function Notify_StartVenting()
{
    Super.StartVenting();
}

simulated function Notify_StopVenting()
{
    Super.StopVenting();
}

simulated function Notify_LGArcOff()
{
    bArcsEnabled = False;
    KillArcs();
}

simulated function Notify_LGArcOn()
{
    bArcsEnabled = True;

    if (HasLightningAmmo() && Level.DetailMode > DM_Low)
        InitArcs();
}

simulated function Notify_LeverUp()
{
	class'BUtil'.static.PlayFullSound(self, LeverUpSound, true);
	
	AmbientSound = IdleAmbientSound;
}

simulated function Notify_LeverDown()
{
	class'BUtil'.static.PlayFullSound(self, LeverDownSound, true);
	
	AmbientSound = VentCoolantSound;
}

simulated function Notify_LeverPull()
{
	class'BUtil'.static.PlayFullSound(self, LeverPullSound, true);
}

simulated function Notify_LeverPush()
{
	class'BUtil'.static.PlayFullSound(self, LeverPushSound, true);
}

simulated function Destroyed()
{
    KillClawSparks();
    KillArcs();
    KillChargeSpiral();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    LeverUpSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-LeverUp',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
    LeverDownSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-LeverDown',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
    LeverPullSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-LeverPull',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
    LeverPushSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-LeverPush',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	OverheatSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Overheat',Volume=1.000000,Radius=48.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	OverheatSelfDamage=25
	IdleAmbientSound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Ambient'
	VentCoolantSound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Coolant'
	
	BatteryChargeLoopSound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Charge'
	BatteryDischargeSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-SecFire',Volume=1.000000,Radius=48.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	BatteryChargeMinPitch=1.000000
	BatteryChargeMaxPitch=2.000000
	
	BatteryChargeInterval=0.200000
	BatteryChargePerInterval=4.000000
	BatteryAmmoInterval=0.200000
	BatteryHeatPerSecond=5.000000
	BatteryUnderwaterHeatPerSecond=10.000000

	bShowHUDWeaponBattery=True
	HUDWeaponBatteryIcon=Texture'BWKF_WD004_HVC9_T.Icons.Hud_Battery'
	HUDWeaponBatteryValue=0
	
    MaxHeatLevel=100.000000
    PassiveCoolingRate=5.000000
    PassiveCoolingDelay=5.000000
    VentCoolingRate=25.000000
    HeatPerSecond=12.500000

    bShowChargingBar=True

    FireModeClass(0)=Class'BW_WD004_KF.Weapon_HVCLightningGun_PrimaryFire'
    FireModeClass(1)=Class'BW_WD004_KF.Weapon_HVCLightningGun_SecondaryFire'
    MeleeFireClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_MeleeFire'
    PickupClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_Pickup'
    AttachmentClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_Attachment'

    WeaponReloadAnim=HAMR_BW_Reload
    ItemName="HVC-Mk9 Lightning Gun"
    Description="Krao, the mindless, virtually limitless alien swarm used by the Skrith has caused the appearance of weapons such as shotguns and heavy spread weapons, as well as many unusual designs and inventions, including electrical armaments. The HVC (High Voltage Cannon) Mk9 is one such device, making its first appearance during the second Human-Skrith war. Designed by Nexron Defence, pioneers in terran energy weapon technology, the HVC is indeed suited to destroying Krao drones in vast quantities. In battlefield trials, the 'lightning gun' has proven to be highly effective in close combat against Krao and occasionally proving useful against Cryons and even Skrith.|Using a large energy cell mounted on the user's backpack, it can produce extremely high-voltage charges of electricity."

    MagCapacity=50

    Mesh=Mesh'BWKF_WD004_HVC9_A.HVCMk9_FP_Mesh'

    WeaponModes(0)=(ModeName="Stream",ModeID="WM_FullAuto")
    WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000,bUnavailable=True)
    WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)

    bShowAmmoAsRounds=True
    CurrentWeaponMode=0

    Priority=12
    InventoryGroup=4
    GroupOffset=15
    Weight=12.000000
    bModeZeroCanDryFire=True

    PlayerIronSightFOV=55
    ZoomTime=0.55
    FastZoomOutTime=0.45
    bHasAimingMode=True

    HudImage=Texture'BWKF_WD004_HVC9_T.Icons.MedIcon_LG_Unselected'
    SelectedHudImage=Texture'BWKF_WD004_HVC9_T.Icons.MedIcon_LG_Selected'
    TraderInfoTexture=Texture'BWKF_WD004_HVC9_T.Icons.MedIcon_LG'

    AmmoIcon=Texture'BWKF_WD004_HVC9_T.Icons.Hud_AmmoLG'
    HUDChargeIcon=Texture'BWKF_WD004_HVC9_T.Icons.Hud_Heat'

    DrawScale=0.300000
    PlayerViewOffset=(X=-15.000000,Y=3.000000,Z=-5.000000)
    SelectSoundRef="BWKF_WD004_HVC6_SN.LightningGun.LG-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)

    WeaponInertiaADSScale=0.01
    BobDamping=0.5

    SlideInSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-SlideClose',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    SlideOutSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-SlideOpen',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    ClipInSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-ShellIn')

    bIsTier2Weapon=True
}