using Unity.Entities;
using UnityEngine;
using Unity.Mathematics;
using Unity.Burst;
using UnityEngine.InputSystem;

[BurstCompile]
[UpdateInGroup(typeof(SimulationSystemGroup))]
public partial struct MouseInputSystem : ISystem
{
    public void OnUpdate(ref SystemState state)
    {
        var mouse = Mouse.current;
        if (mouse == null) return; // no mouse detected
            
        // Check left button pressed this frame
        if (!mouse.leftButton.wasPressedThisFrame)
            return;

        // Cast a ray from the camera
        Vector2 screenPos = mouse.position.ReadValue();
        Ray ray = Camera.main.ScreenPointToRay(screenPos);

        float t = -ray.origin.y / ray.direction.y;
        if (t < 0) return; // ray points away from plane

        float3 hitPoint = ray.origin + ray.direction * t;

        int2 coordinate = new int2((int)math.floor(hitPoint.x), (int)math.floor(hitPoint.z));

        Entity clickEntity = state.EntityManager.CreateEntity();
        state.EntityManager.AddComponentData(clickEntity, new MouseClickEventComponent
        {
            coordinate = coordinate
        });
    }
}
