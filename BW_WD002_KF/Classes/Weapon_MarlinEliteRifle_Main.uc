class Weapon_MarlinEliteRifle_Main extends BallisticWeapon;

var name SelectedEmptyReloadEndAnimation;

var Weapon_MarlinEliteRifle_ChargeEffect GaussEffects[8];
var float GaussCharge;
var float GaussDelayRemaining;
var float GaussEffectAccumulator;

var int GaussEffectsSpawned;

var bool bGaussChargePending;
var bool bGaussCharging;
var bool bGaussReady;

var() Sound GaussChargeSound;
var() Sound GaussHumSound;
var float GaussHumAccumulator;

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (MagAmmoRemaining <= 0)
        SelectAnim = 'PulloutEmpty';
    else
        SelectAnim = default.SelectAnim;

    Super.BringUp(PrevWeapon);

    StartGaussCharging(2.0);
    bShowHUDWeaponBattery = true;
    HUDWeaponBatteryValue = 0;
}

simulated function bool PutDown()
{
    if (MagAmmoRemaining <= 0)
        PutDownAnim = 'PutawayEmpty';
    else
        PutDownAnim = default.PutDownAnim;

    if (Super.PutDown())
    {
        bShowHUDWeaponBattery = false;
		ResetGaussCharging();
        return true;
    }

    return false;
}

simulated event Destroyed()
{
    ResetGaussCharging();

    Super.Destroyed();
}

simulated function PlayIdle()
{
    // Preserve normal melee preparation.
    if (MeleeState == MS_Pending)
    {
        Super.PlayIdle();
        return;
    }

    if (MagAmmoRemaining <= 0)
    {
        if (bAimingRifle)
        {
            if (HasAnim('SightIdleEmpty'))
            {
                PlayAnim('SightIdleEmpty', 1.0);
                FreezeAnimAt(0.0);
            }
            else
                Super.PlayIdle();
        }
        else if (HasAnim('IdleEmpty'))
            LoopAnim('IdleEmpty', 1.0);
        else
            Super.PlayIdle();
    }
    else
        Super.PlayIdle();
}


//=============================================================================
// GAUSS CHARGING
//=============================================================================

simulated function StartGaussHum()
{
    if (GaussHumSound == None)
        return;

    AmbientSound = GaussHumSound;
    SoundPitch = 64;
}

simulated function StopGaussHum()
{
    AmbientSound = None;
    SoundPitch = 64;
}

simulated function StartGaussCharging(float InitialDelay)
{
    ResetGaussCharging();

    GaussCharge = 0.0;
    GaussDelayRemaining = InitialDelay;
    GaussEffectAccumulator = 0.0;
    GaussEffectsSpawned = 0;

    bGaussReady = false;
    bGaussCharging = false;
    bGaussChargePending = true;
	HUDWeaponBatteryValue = 0;
}

simulated function ResetGaussCharging()
{
    local int i;

    StopGaussHum();

    GaussCharge = 0.0;
    GaussDelayRemaining = 0.0;
    GaussEffectAccumulator = 0.0;
    GaussHumAccumulator = 0.0;
    GaussEffectsSpawned = 0;

    bGaussReady = false;
    bGaussCharging = false;
    bGaussChargePending = false;

    for (i = 0; i < 8; i++)
    {
        if (GaussEffects[i] != None)
        {
            GaussEffects[i].Destroy();
            GaussEffects[i] = None;
        }
    }

    UpdateThirdPersonGaussEffects();
}

simulated function SpawnGaussEffect(int EffectIndex)
{
    local name BoneName;

    if (EffectIndex < 0 || EffectIndex >= 8)
        return;

    if (GaussEffects[EffectIndex] != None)
        return;

    BoneName = 'GaussCharge1';

    switch (EffectIndex)
    {
        case 0: BoneName = 'GaussCharge1'; break;
        case 1: BoneName = 'GaussCharge2'; break;
        case 2: BoneName = 'GaussCharge3'; break;
        case 3: BoneName = 'GaussCharge4'; break;
        case 4: BoneName = 'GaussCharge5'; break;
        case 5: BoneName = 'GaussCharge6'; break;
        case 6: BoneName = 'GaussCharge7'; break;
        case 7: BoneName = 'GaussCharge8'; break;
    }

    GaussEffects[EffectIndex] = Spawn(class'Weapon_MarlinEliteRifle_ChargeEffect');

    if (GaussEffects[EffectIndex] != None)
    {
        class'BallisticEmitter'.static.ScaleEmitter(GaussEffects[EffectIndex], 0.3);
        AttachToBone(GaussEffects[EffectIndex], BoneName);
    }
}

simulated function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);

    if (bGaussChargePending)
    {
        GaussDelayRemaining -= DeltaTime;

        if (GaussDelayRemaining <= 0.0)
        {
            bGaussChargePending = false;
            bGaussCharging = true;
            GaussEffectAccumulator = 0.0;

            StartGaussHum();
        }
    }

    if (!bGaussCharging)
        return;

    // Track total charging time for smooth pitch progression.
    GaussHumAccumulator += DeltaTime;

    // Smoothly increase hum pitch from 48 to 96 over eight seconds.
    SoundPitch = 48 + int(FMin(GaussHumAccumulator / 8.0, 1.0) * 48.0);

    // Spawn one visual effect every second.
    GaussEffectAccumulator += DeltaTime;

    while (GaussEffectAccumulator >= 1.0 && GaussEffectsSpawned < 8)
    {
        GaussEffectAccumulator -= 1.0;
        SpawnGaussEffect(GaussEffectsSpawned);
        GaussEffectsSpawned++;
    }

    UpdateThirdPersonGaussEffects();

    // Increase charge continuously over eight seconds.
    GaussCharge = FMin(GaussCharge + (DeltaTime / 8.0), 1.0);
	HUDWeaponBatteryValue = int(GaussCharge * 100);

    if (GaussCharge >= 1.0)
    {
        GaussCharge = 1.0;
        bGaussCharging = false;
        bGaussReady = true;

        // Keep the hum playing at maximum pitch.
        SoundPitch = 96;

        PlaySound(GaussChargeSound,, 1.0,, 32);
    }
}

simulated function UpdateThirdPersonGaussEffects()
{
    local Weapon_MarlinEliteRifle_Attachment GaussAttachment;

    GaussAttachment = Weapon_MarlinEliteRifle_Attachment(ThirdPersonActor);

    if (GaussAttachment != None)
        GaussAttachment.SetGaussEffectCount(GaussEffectsSpawned);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    GaussChargeSound=Sound'BWKF_WD002_Marlin_SN.Marlin.Gauss-Charge'
    GaussHumSound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-BatteryCharge'
	HUDWeaponBatteryIcon=Texture'BWKF_WD002_Marlin_T.Icons.Hud_Battery'

    FireModeClass(0)=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_Attachment'

    SelectSoundRef="BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    CockSound=(Sound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Cock')
    ClipInSound=(Sound=SoundGroup'BWKF_WD002_Marlin_SN.Marlin.Mar-Shell')

    WeaponReloadAnim=Reload_Winchester
    ItemName="Redwood 6000 'ThunderStag'"
    Description="Redwood Firearms are well known for their high-quality hunting and sporting rifles and ammunition. Building on the success of their 6000 Deermaster, Redwood introduced the '9000 ThunderStag', a specialised sporting rifle designed to deliver exceptional accuracy and stopping power at extreme ranges. Unlike its predecessor, the ThunderStag incorporates an experimental Gauss acceleration system, using an integrated electromagnetic charging assembly to dramatically increase the velocity and impact of its specially designed ammunition. While its complex charging mechanism and lengthy recharge cycle make it impractical for military service, the ThunderStag has become a prized weapon among specialist hunters and competitive marksmen. Its powerful construction and reinforced wooden stock also make it a formidable blunt instrument should the user find themselves in a desperate situation."

	SightOffset=(Z=-2.875000)

    MagCapacity=8

    Mesh=Mesh'BWKF_WD002_Marlin_A.Marlin_FP_Mesh'
    DrawScale=2.000000

    WeaponModes(0)=(ModeName="Lever Action",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000)
    WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
    CurrentWeaponMode=0

    Priority=6
    InventoryGroup=3
    GroupOffset=8
    Weight=6.000000
    bModeZeroCanDryFire=True
    SellValue=300
    bPlusOne=True
    bShowAmmoAsRounds=True

    bShovelLoadPrimary=True
    bShovelLoadEmptyStart=True
    bShovelLoadEmptyLoop=True
    bShovelLoadEmptyEnd=True
    ShovelReloadStartAnimation=ReloadStart
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadEnd
    ShovelReloadEmptyStartAnimation=ReloadStartEmpty
    ShovelReloadEmptyLoopAnimation=ReloadLoopEmpty
    ShovelReloadEmptyEndAnimation=ReloadEndEmptyNormal

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True
    WeaponInertiaADSScale=0.005

    HudImage=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_MarlinElite_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_MarlinElite_Selected'
    TraderInfoTexture=Texture'BWKF_WD002_Marlin_T.Icons.MedIcon_MarlinElite'

    PlayerViewOffset=(X=7.000000,Y=7.000000,Z=-7.000000)
    SightFXClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_SightLEDS'
    SightFXBone="tip"
}