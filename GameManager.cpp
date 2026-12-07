

#include "Main.h"
#include "GameManager.h"




GameManager* GameManager::m_Instance = nullptr;





GameManager::GameManager()
{
	m_Instance = this;


}




GameManager::~GameManager()
{
	m_RenderManger.WaitGPU();
}





void GameManager::Update()
{
	m_Light.Update();
	m_Camera.Update();
	m_Field.Update();
	m_TestObject.Update();
	m_Polygon2D.Update();
	m_Tree.Update();
}


void GameManager::Draw()
{
	m_RenderManger.DrawShadowBegin();


	m_Light.Draw();

	if (m_RenderManger.GetSceneSettings().ShowTerrain)
        m_MeshField.DrawShadow();

	//m_TestObject.DrawShadow();

	//m_Sky.Draw();
	//m_Field.Draw();



	m_RenderManger.DrawBegin();


	m_Camera.Draw();
	//m_Sky.Draw();
	if (m_RenderManger.GetSceneSettings().ShowTerrain)
        m_MeshField.Draw();
	if (m_RenderManger.GetSceneSettings().ShowWater)
        m_Water.Draw();
	//m_Field.Draw();
	//m_TestObject.Draw();


	//m_Tree.Draw();

	m_RenderManger.DrawEnd();
}


