using System.Collections;
using NUnit.Framework;
using Unity.Entities;
using UnityEngine;
using UnityEngine.TestTools;

public class ECSTestsFixture
{
    protected World m_PreviousWorld;
    protected World World => m_PreviousWorld;
    protected EntityManager m_Manager => m_PreviousWorld.EntityManager;

    [SetUp]
    public virtual void Setup()
    {
        m_PreviousWorld = new World("Test World");
        World.DefaultGameObjectInjectionWorld = m_PreviousWorld;
    }

    [TearDown]
    public virtual void TearDown()
    {
        m_PreviousWorld.Dispose();
        World.DefaultGameObjectInjectionWorld = null;
    }
}

namespace Tests
{
    public struct TestComponent : IComponentData
    {
        public int value;
    }

    public partial struct TestSystem : ISystem
    {
        public void OnUpdate(ref SystemState state)
        {
            foreach (var testComponent in SystemAPI.Query<RefRW<TestComponent>>())
            {
                testComponent.ValueRW.value += 1;
            }
        }
    }

    public class MyTestFixture : ECSTestsFixture
    {
        [Test]
        public void MyCoolTest()
        {
            var entity = m_Manager.CreateEntity();
            m_Manager.AddComponentData(entity, new TestComponent
            {
                value = 1
            });

            var system = World.CreateSystem<TestSystem>();
            system.Update(World.Unmanaged);

            Assert.AreEqual(m_Manager.GetComponentData<TestComponent>(entity).value, 2);
        }
    }

    public class NewTestScript
    {
        // A Test behaves as an ordinary method
        [Test]
        public void NewTestScriptSimplePasses()
        {
            // Use the Assert class to test conditions
        }

        // A UnityTest behaves like a coroutine in Play Mode. In Edit Mode you can use
        // `yield return null;` to skip a frame.
        [UnityTest]
        public IEnumerator NewTestScriptWithEnumeratorPasses()
        {
            Assert.AreEqual(1, 1);
            // Use the Assert class to test conditions.
            // Use yield to skip a frame.
            yield return null;
        }
    }
}
