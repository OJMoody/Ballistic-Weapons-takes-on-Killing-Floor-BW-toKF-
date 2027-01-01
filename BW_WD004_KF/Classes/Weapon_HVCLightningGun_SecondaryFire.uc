class Weapon_HVCLightningGun_SecondaryFire extends BallisticInstantFire;

//=============================================================================
// CHARGING
//=============================================================================

simulated function bool AllowFire()
{
    local Weapon_HVCLightningGun_Main LG;

    LG = Weapon_HVCLightningGun_Main(Weapon);

    if (LG != None && LG.bBatteryDischarging)
        return Super(WeaponFire).AllowFire();

    return Super.AllowFire();
}

simulated event ModeDoFire()
{
    local Weapon_HVCLightningGun_Main LG;

    LG = Weapon_HVCLightningGun_Main(Weapon);

    if (LG == None)
        return;

    // Clear the automatic discharge flag, but allow the shot to execute.
    if (LG.bBatteryAutoDischarged)
        LG.bBatteryAutoDischarged = False;

    // Ensure the battery has been discharged.
    if (!LG.bBatteryDischarging)
        LG.DischargeBattery();

    if (!LG.bBatteryDischarging)
        return;

    // Prevent the same battery discharge from firing twice.
    if (LG.bBatteryDischargeFired)
        return;

    LG.bBatteryDischargeFired = True;

    // Execute the BallisticInstantFire firing pipeline.
	Super.ModeDoFire();

	// Play the secondary discharge sound.
	class'BUtil'.static.PlayFullSound(LG, LG.BatteryDischargeSound, true);

	// Play the secondary discharge animation.
	LG.PlayAnim('Fire2', 1.0, 0.1);

	// Apply electrical feedback if the weapon overheated.
	LG.ApplyOverheatDamage();
}

simulated function PlayPreFire()
{
    local Weapon_HVCLightningGun_Main LG;

    LG = Weapon_HVCLightningGun_Main(Weapon);

    if (LG != None)
        LG.InitChargeSpiral();

    Super.PlayPreFire();
}

simulated function StopFiring()
{
    local Weapon_HVCLightningGun_Main LG;

    Super.StopFiring();

    LG = Weapon_HVCLightningGun_Main(Weapon);

    if (LG != None)
        LG.EndBatteryCharge();
}

//=============================================================================
// TRACE
//=============================================================================

function DoTrace(Vector Start, Rotator Dir)
{
    local Vector X, Y, Z, End, HitLocation, HitNormal, ArcEnd;
    local Actor Other;
    local KFWeaponAttachment WeapAttach;
    local array<int> HitPoints;
    local KFPawn HitPawn;
    local int HitDamage;
	local bool bHitImpact;

    MaxRange();

    Weapon.GetViewAxes(X, Y, Z);

    if (Weapon.WeaponCentered())
        ArcEnd = Instigator.Location + Weapon.EffectOffset.X * X + 1.5 * Weapon.EffectOffset.Z * Z;
    else
        ArcEnd = Instigator.Location + Instigator.CalcDrawOffset(Weapon)
            + Weapon.EffectOffset.X * X
            + Weapon.Hand * Weapon.EffectOffset.Y * Y
            + Weapon.EffectOffset.Z * Z;

    X = Vector(Dir);
    End = Start + TraceRange * X;

    Other = Instigator.HitPointTrace(HitLocation, HitNormal, End, HitPoints, Start,, 1);

    if (Other != None && Other != Instigator && Other.Base != Instigator)
    {
        bHitImpact = True;
		
		WeapAttach = KFWeaponAttachment(Weapon.ThirdPersonActor);

        if (!Other.bWorldGeometry)
        {
            if (!Other.IsA('HitScanBlockingVolume') && !Other.IsA('ExtendedZCollision'))
            {
                if (WeapAttach != None)
                {
                    if (BallisticAttachment(WeapAttach) != None)
                        BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

                    WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
                }
            }

            // Scale direct damage using the battery's stored discharge damage.
            HitDamage = int(Weapon_HVCLightningGun_Main(Weapon).BatteryDischargeDamage);

            HitPawn = KFPawn(Other);

            if (HitPawn != None)
            {
                if (!HitPawn.bDeleteMe)
                    HitPawn.ProcessLocationalDamage(HitDamage, Instigator, HitLocation, Momentum * X, DamageType, HitPoints);
            }
            else
            {
                Other.TakeDamage(HitDamage, Instigator, HitLocation, Momentum * X, DamageType);
            }
        }
        else
        {
            HitLocation += 2.0 * HitNormal;

            if (WeapAttach != None)
            {
                if (BallisticAttachment(WeapAttach) != None)
                    BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

                WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
            }
        }
    }
    else
    {
        HitLocation = End;
        HitNormal = Normal(Start - End);
    }
	
	if (bHitImpact)
	{
		TargetedHurtRadius(
			Weapon_HVCLightningGun_Main(Weapon).BatteryDischargeDamage * 0.5,
			192,
			DamageType,
			2000,
			HitLocation,
			Other
		);
	}
}


//=============================================================================
// SPLASH DAMAGE
//=============================================================================

simulated function TargetedHurtRadius
(
    float DamageAmount,
    float DamageRadius,
    class<DamageType> DamageType,
    float Momentum,
    vector HitLocation,
    optional Actor Victim
)
{
    local Actor Victims;
    local float DamageScale, Dist;
    local vector Dir;

    if (Instigator == None)
		return;

    foreach Instigator.VisibleCollidingActors(class'Actor', Victims, DamageRadius, HitLocation)
    {
        if (Victims.Role == ROLE_Authority &&
            !Victims.IsA('FluidSurfaceInfo') &&
            Victims != Victim)
        {
            Dir = Victims.Location - HitLocation;
            Dist = FMax(1, VSize(Dir));
            Dir = Dir / Dist;

            DamageScale = 1 - FMax(0, (Dist - Victims.CollisionRadius) / DamageRadius);

            class'BallisticDamageType'.static.GenericHurt
            (
                Victims,
                DamageScale * DamageAmount,
                Instigator,
                Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * Dir,
                DamageScale * Momentum * Dir,
                DamageType
            );
        }
    }
}

defaultproperties
{
    TraceRange=5000.000000
    FireRate=1.000000
    AmmoPerFire=0
    bWaitForRelease=True
    bModeExclusive=True
    bFireOnRelease=True
	FireSound=None
	StereoFireSound=None
	StereoFireSoundRef=""
	FlashEmitterClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_AltFlashEmitter'
}