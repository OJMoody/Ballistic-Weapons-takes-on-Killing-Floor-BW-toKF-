//=============================================================================
// Weapon_G5Bazooka_ImpactManager.
//
// ImpactManager subclass for RPG-7 Rockets
//
// by Nolan "Dark Carnivour" Richert.
// Copyright(c) 2005 RuneStorm. All Rights Reserved.
//=============================================================================
class Weapon_G5Bazooka_ImpactManager extends BCImpactManager;

var() float		SurfaceRange;
var() float		MinFluidDepth;

simulated function SpawnEffects (int HitSurfaceType, vector Norm, optional byte Flags)
{
	local vector WLoc, WNorm;
	local bool bHitWater;
	local float ImpactDepth;

	if (Level.NetMode == NM_DedicatedServer)
		return;

	if (PhysicsVolume.bWaterVolume)
	{
		bHitWater = !PhysicsVolume.TraceThisActor(WLoc, WNorm, Location, Location + vect(0,0,1)*SurfaceRange);
		ImpactDepth = WLoc.Z - Location.Z;
		if (ImpactDepth > MinFluidDepth)
		{
			if (bHitWater && ImpactDepth < SurfaceRange)
				Spawn (Class'BW_Core_KF.IE_WaterSurfaceBlast', Owner,, WLoc);
			HitEffects[0]=Class'BW_Core_KF.IE_UnderWaterExplosion';
			HitSounds[0]=SoundGroup'BWKF_Core_SN.Explosions.Explode-UW';
		}
	}
	super.SpawnEffects(HitSurfaceType, Norm, Flags);
}

defaultproperties
{
     SurfaceRange=384.000000
     MinFluidDepth=128.000000
     HitEffects(0)=Class'BW_WD002_KF.Weapon_G5Bazooka_ExplsionIE'
     HitDecals(0)=Class'BW_WD002_KF.Weapon_G5Bazooka_ExplosionAD'
     HitSounds(0)=SoundGroup'BWKF_Core_SN.Explosions.Explode'
     HitSoundVolume=1.000000
     HitSoundRadius=2048.000000
     EffectBackOff=0.000000
}