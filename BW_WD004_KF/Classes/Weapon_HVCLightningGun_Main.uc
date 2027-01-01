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


//=============================================================================
// LIGHTNING TRACKING
//=============================================================================

var Weapon_HVCLightningGun_Attachment HVCAttachment;


//=============================================================================
// HEAT SYSTEM
//=============================================================================

simulated function AddHeat(float Amount)
{
    HeatLevel = FMin(HeatLevel + Amount, MaxHeatLevel);

    // Reset the passive cooling delay whenever another shot is fired.
    PassiveCoolingDelayTimer = PassiveCoolingDelay;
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
	
	// Keep the HVC magazine synchronised with its ammunition inventory.
    if (Role == ROLE_Authority && Ammo[0] != None)
    {
        MagAmmoRemaining = Min(Ammo[0].AmmoAmount, MagCapacity);
    }

    // Ensure the persistent first-person flash is removed when firing ends.
    if (FireMode[0] != None && !FireMode[0].bIsFiring)
        Weapon_HVCLightningGun_PrimaryFire(FireMode[0]).StopHVCFlash();

    // Build heat continuously while the primary fire mode is active.
    if (!bIsVenting &&
        FireMode[0] != None &&
        FireMode[0].bIsFiring &&
        HeatLevel < MaxHeatLevel)
    {
        AddHeat(HeatPerSecond * DT);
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
        if (HasActiveZapTargets())
        {
            ClawAlpha = FClamp(ClawAlpha + DT, 0, 1);
        }
        else
        {
            ClawAlpha = FClamp(ClawAlpha - DT / 3, 0, 1);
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

    // Remove decorative arcs when the magazine is empty.
	if (!HasLightningAmmo())
	{
		KillArcs();
	}
	else if (bArcsEnabled && Level.DetailMode > DM_Low)
	{
		if (Arc1 == None || Arc2 == None || Arc3 == None)
			InitArcs();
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

    // Clean up first-person effects.
    if (FireMode[0] != None)
        Weapon_HVCLightningGun_PrimaryFire(FireMode[0]).StopHVCFlash();

    KillClawSparks();
    KillArcs();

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
    if (bVentADSLocked)
    {
        if (IsBWMutActive())
            return false;

        if (bVentInputHeld)
            StopVenting();

        return false;
    }

    return Super.StartFire(Mode);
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

simulated function Destroyed()
{
    KillClawSparks();
    KillArcs();

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    MaxHeatLevel=100.000000
    PassiveCoolingRate=5.000000
    PassiveCoolingDelay=5.000000
    VentCoolingRate=25.000000
    HeatPerSecond=10.000000

    bShowChargingBar=True

    FireModeClass(0)=Class'BW_WD004_KF.Weapon_HVCLightningGun_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_MeleeFire'
    PickupClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_Pickup'
    AttachmentClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_Attachment'

    WeaponReloadAnim=HAMR_BW_Reload
    ItemName="HVC-Mk9 Lightning Gun"
    Description="Krao, the mindless, virtually limitless alien swarm used by the Skrith has caused the appearance of weapons such as shotguns and heavy spread weapons, as well as many unusual designs and inventions, including electrical armaments. The HVC (High Voltage Cannon) Mk9 is one such device, making its first appearance during the second Human-Skrith war. Designed by Nexron Defence, pioneers in terran energy weapon technology, the HVC is indeed suited to destroying Krao drones in vast quantities. In battlefield trials, the 'lightning gun' has proven to be highly effective in close combat against Krao and occasionally proving useful against Cryons and even Skrith.|Using a large energy cell mounted on the user's backpack, it can produce extremely high-voltage charges of electricity."

    MagCapacity=50

    Mesh=Mesh'BWKF_WD004_HVC9_A.HVCMk9_FP_Mesh'

    WeaponModes(0)=(ModeName="Steam",ModeID="WM_FullAuto")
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
    SelectSoundRef="BWKF_WD004_HAMR_SN.HAMR.Art-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)

    WeaponInertiaADSScale=0.01
    BobDamping=0.5

    SlideInSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-SlideClose',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    SlideOutSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-SlideOpen',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    ClipInSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-ShellIn')

    bIsTier2Weapon=True
}