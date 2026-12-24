class Weapon_RSDarkStar_PrimaryFire extends BallisticShotgunFire;

var() Sound SlowBoltSound;
var() Sound RapidBoltSound;
var() Sound FireBombSound;

var bool bFlashEmitterScaled;
var float ModeFireRate;

simulated function bool AllowFire()
{
    if (KFWeapon(Weapon).bIsReloading && KFWeapon(Weapon).MagAmmoRemaining < 2)
        return false;
		
	if (BallisticWeapon(Weapon) != None
		&& BallisticWeapon(Weapon).IsHoldingMelee())
	{
		return false;
	}

    if (KFPawn(Instigator).SecondaryItem != None)
        return false;

    if (KFPawn(Instigator).bThrowingNade)
        return false;

    if (Level.TimeSeconds - LastClickTime > FireRate)
        LastClickTime = Level.TimeSeconds;

    if (KFWeapon(Weapon).MagAmmoRemaining < 1)
        return false;

    return true;
}

function float GetFireSpeed()
{
    local float BaseFireSpeed;
    local BW_PlayerReplicationInfo BWPRI;

    BaseFireSpeed = Super.GetFireSpeed();

    if (ModeFireRate > 0.0)
        BaseFireSpeed *= Default.FireRate / ModeFireRate;

    if (Instigator != None)
        BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    // 10% faster fire rate during Devil Within.
    if (BWPRI != None && BWPRI.bDarkRampageActivate)
        BaseFireSpeed *= 1.1;

    return BaseFireSpeed;
}

function PlayFiring()
{
    // Keep Rapid Bolts animation speed independent
    // of the accelerated firing interval.
    if (FireAnim == 'Fire2')
        FireAnimRate = Default.FireAnimRate * Super.GetFireSpeed();

    Super.PlayFiring();
}

simulated event ModeDoFire()
{
    local BallisticWeapon BW;
    local BW_PlayerReplicationInfo BWPRI;
    local Weapon_RSDarkStar_Main DarkStar;
    local bool bHasSouls;

    BW = BallisticWeapon(Weapon);
    DarkStar = Weapon_RSDarkStar_Main(Weapon);

    if (BW == None)
        return;

    if (Instigator == None)
        return;

    if (Instigator.Controller == None)
        return;

    // Firebomb resource cost.
    if (!bAltFire)
    {
        if (BW.CurrentWeaponMode == 2)
        {
            if (BW.Role == ROLE_Authority)
            {
                // Do not charge anything if the shot cannot fire.
                if (!AllowFire())
                    return;

                BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

                bHasSouls = false;

                if (BWPRI != None)
                {
                    if (BWPRI.DarkStarSoulCount >= 5)
                        bHasSouls = true;
                }

                if (bHasSouls)
                {
                    // Spend 5 Souls.
                    BWPRI.DarkStarSoulCount -= 5;
                    BWPRI.NetUpdateTime = Level.TimeSeconds - 1;
                }
                else
                {
                    // Insufficient Souls: deal 10 damage instead.
                    Instigator.TakeDamage(
                        10,
                        None,
                        Instigator.Location,
                        vect(0,0,0),
                        class'Weapon_RSDarkStar_DTSelfDamage'
                    );

                    // Play the self-damage sound alongside the Firebomb sound.
                    if (DarkStar != None)
                        DarkStar.PlayDevilWithinActivateSound();
                }
            }
        }
    }

    // Preserve the existing magazine ammunition cost.
    Load = AmmoPerFire;

    Super.ModeDoFire();
}

simulated function SwitchWeaponMode(byte NewMode)
{
    Super.SwitchWeaponMode(NewMode);

    ProjPerFire = 1;

    if (NewMode == 0)
    {
        // Slow Bolts
        ProjectileClass = Class'BW_WD002_KF.Weapon_RSDarkStar_ProjectileSlow';

        AmmoPerFire = Default.AmmoPerFire;
		KickMomentum = Default.KickMomentum;
        FireSound = SlowBoltSound;
		FireAnim = Default.FireAnim;
        ModeFireRate = Default.FireRate;
        Spread = Default.Spread;
        maxVerticalRecoilAngle = Default.maxVerticalRecoilAngle;
        maxHorizontalRecoilAngle = Default.maxHorizontalRecoilAngle;
    }
    else if (NewMode == 1)
    {
        // Rapid Bolts
        ProjectileClass = Class'BW_WD002_KF.Weapon_RSDarkStar_ProjectileFast';

        AmmoPerFire = 2;
		KickMomentum = vect(0,0,0);
        FireSound = RapidBoltSound;
		FireAnim = 'Fire2';
        ModeFireRate = 0.16;
        Spread = 100.0;
		RecoilRate=0.02;
        maxVerticalRecoilAngle = 400;
        maxHorizontalRecoilAngle = 100;
    }
    else if (NewMode == 2)
    {
        // Fire Bomb
        ProjectileClass = Class'BW_WD002_KF.Weapon_RSDarkStar_ProjectileFireBomb';

        AmmoPerFire = 16;
		KickMomentum = vect(-60,0,10);
        FireSound = FireBombSound;
		FireAnim = Default.FireAnim;
        ModeFireRate = 0.75;
        Spread = 250.0;
        maxVerticalRecoilAngle = 120;
        maxHorizontalRecoilAngle = 400;
    }
}

function DoFireEffect()
{
    local float SavedLoad;

    SavedLoad = Load;

    // Spawn only one projectile, regardless of ammo cost.
    Load = 1;

    Super.DoFireEffect();

    // Restore the original ammo cost.
    Load = SavedLoad;
}

simulated function InitEffects()
{
    Super.InitEffects();

    if (FlashEmitter != None && !bFlashEmitterScaled)
    {
        // Rotate the first-person muzzle flash 180 degrees around yaw.
        FlashEmitter.SetRotation(FlashEmitter.Rotation + rot(0, 32768, 0));

        // Scale the first-person muzzle flash to 0.3.
        if (BallisticEmitter(FlashEmitter) != None)
        {
            BallisticEmitter(FlashEmitter).ScaleEmitter(FlashEmitter, 0.3);
        }

        bFlashEmitterScaled = true;
    }
}

simulated function DestroyEffects()
{
    Super.DestroyEffects();

    bFlashEmitterScaled = false;
}


//=============================================================================
// DEVIL WITHIN RECOIL
//=============================================================================

function HandleRecoil(float Rec)
{
    local BW_PlayerReplicationInfo BWPRI;

    if (Instigator != None)
        BWPRI = BW_PlayerReplicationInfo(Instigator.PlayerReplicationInfo);

    if (BWPRI != None && BWPRI.bDarkRampageActivate)
        Rec *= 0.8;

    Super.HandleRecoil(Rec);
}


//=============================================================================
// THIRD-PERSON PROJECTILE SPAWN
//=============================================================================

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local BallisticWeapon BW;
    local Weapon_RSDarkStar_Attachment DarkAttachment;

    BW = BallisticWeapon(Weapon);

    if (BW != None && BW.bBWThirdPersonCamera)
    {
        DarkAttachment = Weapon_RSDarkStar_Attachment(BW.ThirdPersonActor);

        if (DarkAttachment != None)
            Start = DarkAttachment.GetTracerStart();
    }

    return Super.SpawnProjectile(Start, Dir);
}


defaultproperties
{
    AmmoClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Ammo'
    ProjectileClass=Class'BW_WD002_KF.Weapon_RSDarkStar_ProjectileSlow'
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_RSDarkStar_FlashEmitterSlow'
	
	SlowBoltSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Fire'
	RapidBoltSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Fire2'
	FireBombSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-FireBall'
	NoAmmoSound=None

    KickMomentum=(X=-30.000000,Z=10.000000)
    ProjPerFire=1
    AmmoPerFire=8
    bAttachSmokeEmitter=True
    TransientSoundVolume=2.0
    TransientSoundRadius=500.000000
    FireSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Fire'
    FireRate=0.9
    FireAnimRate=1.0
    BotRefireRate=0.200000
    aimerror=1.000000
    Spread=50.0
    maxVerticalRecoilAngle=900
    maxHorizontalRecoilAngle=300
    RecoilRate=0.1
}