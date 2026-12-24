class Weapon_XMV850Minigun_Main extends BallisticWeapon;

//=============================================================================
// BARREL ROTATION
//=============================================================================

var float BarrelSpeed;
var float DesiredSpeed;
var int BarrelTurn;

var float RotationSpeeds[3];

var bool bPreSpin;


//=============================================================================
// BARREL MOTOR SOUNDS
//=============================================================================

var() sound BarrelStartSound;
var() sound BarrelStopSound;
var() sound BarrelSpinLoopSound;

var bool bBarrelMotorRunning;


//=============================================================================
// BARREL SPIN CONTROL
//=============================================================================

var bool bPrimarySpinning;

var float SpinUpTime[3];
var float SpinDownTime;


//=============================================================================
// INITIAL AMMO
//=============================================================================

function GiveTo(Pawn Other, optional Pickup Pickup)
{
    Super.GiveTo(Other, Pickup);

    // Set the initial magazine to the ammunition actually supplied.
    // Preserve the existing magazine count when picking up a dropped weapon.
    if (KFWeaponPickup(Pickup) == None || !Pickup.bDropped)
        MagAmmoRemaining = Min(MagCapacity, AmmoAmount(0));
}


//=============================================================================
// BARREL ROTATION
//=============================================================================

simulated function WeaponTick(float DT)
{
    local Rotator BT;

    if (BarrelSpeed > 0)
    {
        BarrelTurn += BarrelSpeed * 655360 * DT;

        BT.Roll = BarrelTurn;
        SetBoneRotation('Barrels', BT);
    }

    super.WeaponTick(DT);
}


//=============================================================================
// BARREL ACCELERATION / DECELERATION
//=============================================================================

simulated function UpdateBarrelSpeed(float DT)
{
    local float TargetSpeed;
    local float SpeedChange;

    if (bPreSpin || bPrimarySpinning)
    {
        TargetSpeed = RotationSpeeds[CurrentWeaponMode];

        SpeedChange = RotationSpeeds[CurrentWeaponMode]
                    / SpinUpTime[CurrentWeaponMode];

        if (BarrelSpeed < TargetSpeed)
            BarrelSpeed = FMin(BarrelSpeed + SpeedChange * DT, TargetSpeed);

        else if (BarrelSpeed > TargetSpeed)
            BarrelSpeed = FMax(BarrelSpeed - SpeedChange * DT, TargetSpeed);
    }
    else
    {
        BarrelSpeed = FMax(BarrelSpeed - DT / SpinDownTime, 0.0);
    }
}

simulated event Tick(float DT)
{
    super.Tick(DT);

    if (bPreSpin && (MagAmmoRemaining <= 0 || bIsReloading || bBallisticReload))
        bPreSpin = false;

    UpdateBarrelSpeed(DT);
    UpdateBarrelSounds();

    if (Role == ROLE_Authority && ThirdPersonActor != None)
        Weapon_XMV850Minigun_Attachment(ThirdPersonActor).BarrelSpeed = BarrelSpeed;
}


//=============================================================================
// MOVEMENT SLOWDOWN
//=============================================================================

simulated function float GetMovementModifierFor(Pawn InPawn)
{
    if (bPreSpin)
        return 0.5;

    return 1.0;
}


//=============================================================================
// BARREL MOTOR SOUNDS
//=============================================================================

simulated function UpdateBarrelSounds()
{
    local bool bMotorActive;

    bMotorActive = (bPreSpin || bPrimarySpinning);

    if (bMotorActive && !bBarrelMotorRunning)
    {
        bBarrelMotorRunning = true;

        PlaySound(BarrelStartSound,, 1.0,, 64);
    }

    if (bBarrelMotorRunning)
    {
        if (BarrelSpeed > 0.0)
        {
            AmbientSound = BarrelSpinLoopSound;
            SoundPitch = byte(32 + 95 * BarrelSpeed);
            SoundVolume = 180;
            SoundRadius = 64;
        }
        else if (!bMotorActive)
        {
            AmbientSound = None;
            SoundPitch = 64;

            bBarrelMotorRunning = false;

            PlaySound(BarrelStopSound,, 1.0,, 64);
        }
    }
}


//=============================================================================
// PUT DOWN
//=============================================================================

simulated function bool PutDown()
{
    bPreSpin = false;

    return Super.PutDown();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	RotationSpeeds(0)=0.333333
	RotationSpeeds(1)=0.666667
	RotationSpeeds(2)=1.000000
	
	SpinUpTime(0)=2.000000
	SpinUpTime(1)=4.000000
	SpinUpTime(2)=6.000000

	SpinDownTime=2.000000
	
	BarrelStartSound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-BarrelStart'
	BarrelStopSound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-BarrelStop'
	BarrelSpinLoopSound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-BarrelSpinLoop'
	
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_XMV850Minigun_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_XMV850Minigun_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_Attachment'

	SelectSoundRef="BWKF_WD002_XMV_SN.XMV850.XMV-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	ClipHitSound=(Sound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-Pack')
    ClipOutSound=(Sound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-ClipOut')
    ClipInSound=(Sound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-ClipIn')
	
	WeaponReloadAnim=Reload_Flamethrower
    ItemName="XMV-850 Minigun"
	Description="Anti-Krao weapons are a common thing these days, with many being designed specifically to kill as many as possible in a short time. However, no infantry weapon does this better, than the XMV-850. A weapon to be feared, this monster is capable of firing as many as sixty 5.56mm rounds a second. While most miniguns are capable of firing ten or twelve thousand rounds-per-minute, the XMV-850 has been designed for infantry use, as a fire-rate that high, would generate far to much recoil. To make the weapon usable in a defensive position, it can be deployed to stabilise it, and allows the user to become that much more effective. To help with recoil, and allow the soldier to use the weapon more efectively when not deployed, the fire-rate can be limited to a lower RPM. Though not terribly accurate or damaging, the fact that it can pour out bullets at such a rate, means that it will be difficult to miss the target."
	
    MagCapacity=800

    Mesh=Mesh'BWKF_WD002_XMV_A.XMV850_FP_Mesh'

	WeaponModes(0)=(ModeName="1200 RPM",ModeID="WM_FullAuto")
	WeaponModes(1)=(ModeName="2400 RPM",ModeID="WM_FullAuto")
	WeaponModes(2)=(ModeName="3600 RPM",ModeID="WM_FullAuto")
	CurrentWeaponMode=0

    Priority=15
    InventoryGroup=4
    GroupOffset=7
    Weight=15.000000
    bModeZeroCanDryFire=True
    SellValue=2000
	bPlusOne=False

    PlayerIronSightFOV=65
    ZoomTime=0.8
    FastZoomOutTime=0.4
    bHasAimingMode=True
	WeaponInertiaADSScale=0.05
	BobDamping=0.5

	HudImage=Texture'BWKF_WD002_XMV_T.Icons.MedIcon_XMV850_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_XMV_T.Icons.MedIcon_XMV850_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_XMV_T.Icons.MedIcon_XMV850'

	SightOffset=(X=35.000000)
    PlayerViewOffset=(X=40.000000,Y=10.000000,Z=0.000000)
	DrawScale=0.3
    SightFXClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_SightLEDS'
    SightFXBone="SightTip"
	
	bIsTier3Weapon=True
}