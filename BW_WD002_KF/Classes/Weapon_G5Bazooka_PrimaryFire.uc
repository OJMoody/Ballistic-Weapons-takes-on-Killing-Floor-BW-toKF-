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

function DoFireEffect()
{
    local Vector StartProj, StartTrace, X, Y, Z;
    local Rotator R, Aim;
    local Vector HitLocation, HitNormal;
    local Vector MortarEnd;
    local Actor Other;
    local Weapon_G5Bazooka_Main G5;
    local int p;
    local int SpawnCount;
    local float theta;

    G5 = Weapon_G5Bazooka_Main(Weapon);

    Instigator.MakeNoise(1.0);
    Weapon.GetViewAxes(X, Y, Z);

    StartTrace = Instigator.Location + Instigator.EyePosition();
    StartProj = StartTrace + X * ProjSpawnOffset.X;

    if (!Weapon.WeaponCentered() && !KFWeap.bAimingRifle)
        StartProj = StartProj
            + Weapon.Hand * Y * ProjSpawnOffset.Y
            + Z * ProjSpawnOffset.Z;

    // Prevent the projectile from spawning through a wall.
    Other = Weapon.Trace(
        HitLocation,
        HitNormal,
        StartProj,
        StartTrace,
        false
    );

    if (Other != None)
        StartProj = HitLocation;

    // Calculate the actual firing direction.
    Aim = AdjustAim(StartProj, AimError);

    // Capture the mortar's fixed destination using that same direction.
    if (G5 != None &&
        G5.Role == ROLE_Authority &&
        G5.CurrentWeaponMode >= 1 &&
        G5.CurrentWeaponMode <= 3 &&
        !G5.bLaserOn)
    {
        MortarEnd = StartTrace + Vector(Aim) * 20000;

        Other = Weapon.Trace(
            HitLocation,
            HitNormal,
            MortarEnd,
            StartTrace,
            true
        );

        if (Other != None)
            G5.TargetLocation = HitLocation;
        else
            G5.TargetLocation = MortarEnd;
    }

    SpawnCount = Max(1, ProjPerFire * int(Load));

    switch (SpreadStyle)
    {
        case SS_Random:
            X = Vector(Aim);

            for (p = 0; p < SpawnCount; p++)
            {
                R.Yaw = Spread * (FRand() - 0.5);
                R.Pitch = Spread * (FRand() - 0.5);
                R.Roll = Spread * (FRand() - 0.5);

                SpawnProjectile(StartProj, Rotator(X >> R));
            }
            break;

        case SS_Line:
            for (p = 0; p < SpawnCount; p++)
            {
                theta = Spread * PI / 32768 *
                    (p - float(SpawnCount - 1) / 2.0);

                X.X = Cos(theta);
                X.Y = Sin(theta);
                X.Z = 0.0;

                SpawnProjectile(StartProj, Rotator(X >> Aim));
            }
            break;

        default:
            SpawnProjectile(StartProj, Aim);
    }
	
	ApplyBackblast();

    if (Instigator != None)
    {
        if (Instigator.Physics != PHYS_Falling)
        {
            Instigator.AddVelocity(KickMomentum >> Instigator.GetViewRotation());
        }
        else if (Instigator.Physics == PHYS_Falling &&
            Instigator.PhysicsVolume.Gravity.Z >
            class'PhysicsVolume'.default.Gravity.Z)
        {
            Instigator.AddVelocity(
                (KickMomentum * LowGravKickMomentumScale)
                >> Instigator.GetViewRotation()
            );
        }
    }
}

simulated event ModeDoFire()
{
    local BallisticWeapon BW;
    local Weapon_G5Bazooka_Main G5;
    local name G5BazookaFireAnim;
    local float G5AnimRate;

    BW = BallisticWeapon(Weapon);
    G5 = Weapon_G5Bazooka_Main(Weapon);

    if (BW != None &&
        BW.Role == ROLE_Authority &&
        BW.Level.NetMode != NM_Standalone &&
        AllowFire())
    {
        G5AnimRate = FireAnimRate;

        if (KFWeap != None && KFWeap.bAimingRifle)
        {
            if ((G5 != None && G5.bLaserOn) ||
                BW.MagAmmoRemaining == 1)
            {
                G5BazookaFireAnim = LastSightShotAnim;
                G5AnimRate = LastShotAnimRate;
            }
            else
                G5BazookaFireAnim = FireAimedAnim;
        }
        else
        {
            if ((G5 != None && G5.bLaserOn) ||
                BW.MagAmmoRemaining == 1)
            {
                G5BazookaFireAnim = LastShotAnim;
                G5AnimRate = LastShotAnimRate;
            }
            else
                G5BazookaFireAnim = FireAnim;
        }

        BW.ClientPlayFireAnimation(
            G5BazookaFireAnim,
            G5AnimRate,
            TweenTime,
            0
        );
    }

    Super.ModeDoFire();
}

function PlayFiring()
{
    local BallisticWeapon BW;
    local Weapon_G5Bazooka_Main G5;
    local name G5BazookaFireAnim;

    BW = BallisticWeapon(Weapon);
    G5 = Weapon_G5Bazooka_Main(Weapon);

    if (BW == None)
    {
        Super.PlayFiring();
        return;
    }

    bSkipFireAnimation = true;
    Super.PlayFiring();
    bSkipFireAnimation = false;

    if (KFWeap != None && KFWeap.bAimingRifle)
    {
        if ((G5 != None && G5.bLaserOn) ||
            BW.MagAmmoRemaining <= 0)
        {
            G5BazookaFireAnim = LastSightShotAnim;
        }
        else if (Weapon.HasAnim(FireAimedAnim))
            G5BazookaFireAnim = FireAimedAnim;
        else
            G5BazookaFireAnim = FireAnim;
    }
    else
    {
        if ((G5 != None && G5.bLaserOn) ||
            BW.MagAmmoRemaining <= 0)
        {
            G5BazookaFireAnim = LastShotAnim;
        }
        else
            G5BazookaFireAnim = FireAnim;
    }

    if (Weapon.Mesh != None && Weapon.HasAnim(G5BazookaFireAnim))
    {
        if (G5BazookaFireAnim == LastShotAnim ||
            G5BazookaFireAnim == LastSightShotAnim)
        {
            Weapon.PlayAnim(
                G5BazookaFireAnim,
                LastShotAnimRate,
                TweenTime
            );
        }
        else
            Weapon.PlayAnim(G5BazookaFireAnim, FireAnimRate, TweenTime);
    }
}

function class<Projectile> GetDesiredProjectileClass()
{
    local Weapon_G5Bazooka_Main G5;

    G5 = Weapon_G5Bazooka_Main(Weapon);

    if (G5 != None)
    {
        // All mortar modes use mortar projectiles.
        if (G5.CurrentWeaponMode >= 1 &&
            G5.CurrentWeaponMode <= 3)
        {
            if (G5.bLaserOn)
                return class'Weapon_G5Bazooka_MortarSeekerRocket';

            return class'Weapon_G5Bazooka_MortarRocket';
        }

        // Standard rocket mode retains its existing laser behaviour.
        if (G5.CurrentWeaponMode == 0 &&
            G5.bLaserOn &&
            !G5.bAimingRifle)
        {
            return class'Weapon_G5Bazooka_SeekerRocket';
        }
    }

    return Super.GetDesiredProjectileClass();
}

function PostSpawnProjectile(Projectile P)
{
    local Weapon_G5Bazooka_Main G5;
    local Weapon_G5Bazooka_MortarRocket Mortar;
    local Weapon_G5Bazooka_MortarSeekerRocket MortarSeeker;

    Super.PostSpawnProjectile(P);

    G5 = Weapon_G5Bazooka_Main(Weapon);

    if (G5 == None)
        return;

    G5.SetCurrentRocket(P);

    if (G5.Role != ROLE_Authority)
        return;

    Mortar = Weapon_G5Bazooka_MortarRocket(P);

    if (Mortar != None)
    {
        // Priority mortar: track the currently locked Zed.
        if ((G5.CurrentWeaponMode == 2 ||
             G5.CurrentWeaponMode == 3) &&
            G5.bG5TargetLocked &&
            G5.G5LockTarget != None)
        {
            Mortar.SetMortarTargetActor(G5.G5LockTarget);
        }
        else
        {
            // Standard mortar: retain the fixed destination.
            Mortar.SetMortarTarget(G5.TargetLocation, false);
        }

        return;
    }

    MortarSeeker = Weapon_G5Bazooka_MortarSeekerRocket(P);

    if (MortarSeeker != None)
        MortarSeeker.SetMortarTarget(G5.TargetLocation, true);
}

function ApplyBackblast()
{
    local KFMonster M;
    local Vector ViewForward;
    local Vector ViewRight;
    local Vector ViewUp;
    local Vector BackDir;
    local Vector BlastOrigin;
    local Vector ToZed;
    local float DistSq;
    local float ConeDot;

    if (Weapon == None ||
        Instigator == None ||
        Weapon.Role != ROLE_Authority)
        return;

    // Get the player's view direction.
    GetAxes(
        Instigator.GetViewRotation(),
        ViewForward,
        ViewRight,
        ViewUp
    );

    // Backblast travels directly behind the player.
    BackDir = -ViewForward;

    // Start slightly behind the player.
    BlastOrigin = Instigator.Location
        + Instigator.EyePosition()
        + BackDir * 35;

    foreach Weapon.RadiusActors(class'KFMonster', M, 300, BlastOrigin)
    {
        if (M == None || M.Health <= 0)
            continue;

        ToZed = M.Location - BlastOrigin;
        DistSq = VSizeSquared(ToZed);

        if (DistSq < 1 || DistSq > 90000)
            continue;

        // Circular 3D cone with a 30-degree half-angle.
        ConeDot = Normal(ToZed) Dot BackDir;

        if (ConeDot < 0.866025)
            continue;

        // Don't damage through walls.
        if (!Weapon.FastTrace(M.Location, BlastOrigin))
            continue;

        M.TakeDamage(
            20,
            Instigator,
            M.Location,
            BackDir * 25000,
            class'KFMod.DamTypeM79Grenade'
        );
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
    FireRate=1.64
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