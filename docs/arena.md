# Arena Design

## MVP greybox
Compact enclosed oval/rounded-rectangle arena; symmetric layout; opposing score zones; center kickoff and ball spawn; outer wall; safe return; team spawn lanes; readable markings and minimap.

## Readability
Zone boundary uses shape, pattern, color and world-space label. Keep track surface visually quiet. Put graffiti/signage above eye level or outside play lanes. Crowd is a massed color field, not thousands of actors. Billboard motion must not compete with ball/objective.

## Environment layers
Gameplay geometry/collision; track materials/markings; barriers/benches/gates/padding; stands/crowd silhouettes; skyline/scaffolding/signage; lighting/atmosphere/VFX/audio; LOD/occlusion.

## Camera
Third-person chase camera with adjustable follow distance, damping, look-ahead, collision avoidance and shake. Keep ball, carrier and nearby threat visible. Avoid disorienting roll. Add tactical minimap.
