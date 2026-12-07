#pragma once


#include "RenderManager.h"
#include "Camera.h"
#include "Field.h"
#include "TestObject.h"
#include "Polygon2D.h"
#include "Sky.h"
#include "Light.h"
#include "Tree.h"
#include "MeshField.h"
#include "Water.h"

class GameManager
{
private:

	static GameManager* m_Instance;

	RenderManager		m_RenderManger;

	Light				m_Light;
	Camera				m_Camera;
	Sky					m_Sky;
	Field				m_Field;
	TestObject			m_TestObject;
	Polygon2D			m_Polygon2D;

	Tree				m_Tree;
	MeshField			m_MeshField;
	Water				m_Water;
public:
	static GameManager* GetInstance() { return m_Instance; }

	GameManager();
	~GameManager();



	void Update();
	void Draw();


};

