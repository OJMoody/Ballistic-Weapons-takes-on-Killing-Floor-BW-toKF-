class BallisticPickup extends KFWeaponPickup;

var() int SecondaryAmmoCost;

//=============================================================================
// ATELIER PREVIEW
//=============================================================================

var() StaticMesh AtelierMesh;
var() float AtelierMeshScale;


defaultproperties
{
    SecondaryAmmoCost=20

    AtelierMeshScale=1.0
}