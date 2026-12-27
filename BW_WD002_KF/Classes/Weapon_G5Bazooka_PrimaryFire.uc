class Weapon_G5Bazooka_PrimaryFire extends BallisticShotgunFire;

var() name LastSightShotAnim;

var() class<Actor>	HatchSmokeClass;
var   Actor			HatchSmoke;
var() Sound			SteamSound;

simulated function InitEffects()
{
    if ((HatchSmokeClass != None) && ((HatchSmoke == None) || HatchSmoke.bDeleteMe) )
	{
		HatchSmoke = Spawn(HatchSmokeClass, Weapon);

		if ( HatchSmoke != None )
			Weapon.AttachToBone(HatchSmoke, 'tip');

		if (Emitter(HatchSmoke) != None)
			class'BallisticEmitter'.static.ScaleEmitter(Emitter(HatchSmoke), Weapon.DrawScale);
		else
			HatchSmoke.SetDrawScale(HatchSmoke.DrawScale * Weapon.DrawScale);

		if (DGVEmitter(HatchSmoke) != None)
			DGVEmitter(HatchSmoke).InitDGV();
	}
	Super.InitEffects();
}

simulated function FlashHatchSmoke()
{
	if (Level.DetailMode < DM_High)
		return;
    if (HatchSmoke != None && Level.TimeSeconds < NextFireTime + 3.0)
	{
		Weapon.PlaySound(SteamSound, SLOT_Misc, 0.3);
		Emitter(HatchSmoke).Emitters[0].SpawnOnTriggerRange.Min = Lerp(((NextFireTime+3.0) - Level.TimeSeconds) / 3.8, 10, 70);
		Emitter(HatchSmoke).Emitters[0].SpawnOnTriggerRange.Max = Emitter(HatchSmoke).Emitters[0].SpawnOnTriggerRange.Min;
        HatchSmoke.Trigger(Weapon, Instigator);
	}
}

simulated function DestroyEffects()
{
	Super.DestroyEffects();

    if (HatchSmoke != None)
	{
		if (Emitter(HatchSmoke) != None)
			Emitter(HatchSmoke).Kill();
		else
			HatchSmoke.Destroy();
	}
}

simulated event ModeDoFire()
{
    local BallisticWeapon BW;
    local name G5BazookaFireAnim;

    BW = BallisticWeapon(Weapon);

    if (BW != None && BW.Role == ROLE_Authority
        && BW.Level.NetMode != NM_Standalone && AllowFire())
    {
        // Select the appropriate firing animation.
        if (KFWeap != None && KFWeap.bAimingRifle)
        {
            if (BW.MagAmmoRemaining == 1 && LastSightShotAnim != '')
                G5BazookaFireAnim = LastSightShotAnim;
            else if (Weapon.HasAnim(FireAimedAnim))
                G5BazookaFireAnim = FireAimedAnim;
            else
                G5BazookaFireAnim = FireAnim;
        }
        else if (BW.MagAmmoRemaining == 1 && LastShotAnim != '')
            G5BazookaFireAnim = LastShotAnim;
        else
            G5BazookaFireAnim = FireAnim;

        BW.ClientPlayFireAnimation(G5BazookaFireAnim, FireAnimRate, TweenTime, 0);
    }

    Super.ModeDoFire();
}

function PlayFiring()
{
    local BallisticWeapon BW;
    local name G5BazookaFireAnim;

    BW = BallisticWeapon(Weapon);

    if (BW == None)
    {
        Super.PlayFiring();
        return;
    }

    // Prevent the inherited function from choosing the wrong final-shot animation.
    bSkipFireAnimation = true;
    Super.PlayFiring();
    bSkipFireAnimation = false;

    // Select the correct G5Bazooka firing animation.
    if (KFWeap != None && KFWeap.bAimingRifle)
    {
        if (BW.MagAmmoRemaining <= 0 && LastSightShotAnim != '')
            G5BazookaFireAnim = LastSightShotAnim;
        else if (Weapon.HasAnim(FireAimedAnim))
            G5BazookaFireAnim = FireAimedAnim;
        else
            G5BazookaFireAnim = FireAnim;
    }
    else if (BW.MagAmmoRemaining <= 0 && LastShotAnim != '')
        G5BazookaFireAnim = LastShotAnim;
    else
        G5BazookaFireAnim = FireAnim;

    // Play the selected animation locally.
    if (Weapon.Mesh != None && Weapon.HasAnim(G5BazookaFireAnim))
    {
        if (BW.MagAmmoRemaining <= 0)
            Weapon.PlayAnim(G5BazookaFireAnim, LastShotAnimRate, TweenTime);
        else
            Weapon.PlayAnim(G5BazookaFireAnim, FireAnimRate, TweenTime);
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    HatchSmokeClass=Class'BW_WD002_KF.Weapon_G5Bazooka_HatchEmitter'
    SteamSound=Sound'BWKF_WD002_G5B_SN.G5.G5-Steam'
	
	AmmoClass=Class'BW_WD002_KF.Weapon_G5Bazooka_Ammo'
    ProjectileClass=Class'BW_WD002_KF.Weapon_G5Bazooka_Rocket'
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_G5Bazooka_FlashEmitter'

    KickMomentum=(X=-45.000000,Z=10.000000)
    ProjPerFire=1
    AmmoPerFire=1
    bAttachSmokeEmitter=True
    TransientSoundVolume=2.0
    TransientSoundRadius=500.000000
    FireSoundRef="BWKF_WD002_G5B_SN.HAMR.G5-Fire"
    StereoFireSoundRef="BWKF_WD002_G5B_SN.G5-Fire"
    NoAmmoSoundRef="KF_PumpSGSnd.SG_DryFire"
    FireRate=1.6
    FireAnimRate=1.0
    BotRefireRate=0.200000
    aimerror=1.000000
    Spread=30.0
    maxVerticalRecoilAngle=800
    maxHorizontalRecoilAngle=400

    FireAimedAnim=SightFire
    LastSightShotAnim=SightFireEmpty
    LastShotAnim=FireEmpty
    LastShotAnimRate=1.0

    //** View shake **//
    ShakeOffsetMag=(X=6.0,Y=2.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=3.0
    ShakeRotMag=(X=50.0,Y=50.0,Z=400.0)
    ShakeRotRate=(X=12500.0,Y=12500.0,Z=12500.0)
    ShakeRotTime=5.0
    bWaitForRelease=True
    bRandomPitchFireSound=false

    bBrassOnCock=True
}