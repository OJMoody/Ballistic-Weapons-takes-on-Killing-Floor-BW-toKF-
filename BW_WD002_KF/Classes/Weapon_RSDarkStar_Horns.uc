class Weapon_RSDarkStar_Horns extends BallisticEmitter;

//=============================================================================
// VISIBILITY CONTROL
//=============================================================================

simulated event PostBeginPlay()
{
    Super.PostBeginPlay();

    // The sprite's depth testing is updated on clients.
    if (Level.NetMode != NM_DedicatedServer)
    {
        SetTimer(0.25, true);
        Timer();
    }
}

simulated event Timer()
{
    local PlayerController PC;

    PC = Level.GetLocalPlayerController();

    if (PC == None || Emitters.Length < 3 || Emitters[2] == None)
        return;

    Emitters[2].ZTest = !PC.LineOfSightTo(self);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	RemoteRole=ROLE_SimulatedProx
    bNetTemporary=False
    Physics=PHYS_Trailer

    AmbientSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-DemonWail'
    bFullVolume=True
    SoundVolume=255
    SoundRadius=32.000000

    Begin Object Class=MeshEmitter Name=MeshEmitter0
        StaticMesh=StaticMesh'BWKF_WD002_RSDS_SM.Effects.Horns'
        UseMeshBlendMode=False
        UseParticleColor=True
        SpinParticles=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.050000,Max=0.050000),Z=(Min=0.000000,Max=0.000000))
        Opacity=0.990000
        CoordinateSystem=PTCS_Relative
        MaxParticles=1
        StartLocationOffset=(X=8.000000,Y=-1.000000,Z=1.000000)
        StartSpinRange=(X=(Min=-0.200000,Max=-0.200000),Z=(Min=0.240000,Max=0.240000))
        LifetimeRange=(Min=0.500000,Max=0.500000)
    End Object
    Emitters(0)=MeshEmitter'BW_WD002_KF.Weapon_RSDarkStar_Horns.MeshEmitter0'

    Begin Object Class=MeshEmitter Name=MeshEmitter1
        StaticMesh=StaticMesh'BWKF_WD002_RSDS_SM.Effects.Horns'
        UseMeshBlendMode=False
        UseParticleColor=True
        SpinParticles=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.050000,Max=0.050000),Z=(Min=0.000000,Max=0.000000))
        CoordinateSystem=PTCS_Relative
        MaxParticles=1
        StartLocationOffset=(X=8.000000,Y=-1.000000,Z=-1.000000)
        StartSpinRange=(X=(Min=-0.200000,Max=-0.200000),Z=(Min=0.260000,Max=0.260000))
        StartSizeRange=(Y=(Min=-1.000000,Max=-1.000000))
        LifetimeRange=(Min=0.500000,Max=0.500000)
    End Object
    Emitters(1)=MeshEmitter'BW_WD002_KF.Weapon_RSDarkStar_Horns.MeshEmitter1'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter0
        ZTest=False
        UniformSize=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.100000,Max=0.100000),Z=(Min=0.000000,Max=0.000000))
        CoordinateSystem=PTCS_Relative
        MaxParticles=1
        StartLocationOffset=(X=6.000000)
        StartSizeRange=(X=(Min=15.000000,Max=15.000000),Y=(Min=15.000000,Max=15.000000),Z=(Min=15.000000,Max=15.000000))
        Texture=Texture'BWKF_Core_T.Particles.FlareB2'
        LifetimeRange=(Min=0.500000,Max=0.500000)
    End Object
    Emitters(2)=SpriteEmitter'BW_WD002_KF.Weapon_RSDarkStar_Horns.SpriteEmitter0'
}