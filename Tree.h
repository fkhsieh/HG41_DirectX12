#pragma once

#include "Model.h"

class Tree
{

private:

	XMFLOAT3		m_Position{ 0.0f, 0.0f, 0.0f };
	XMFLOAT3		m_Rotation{ 0.0f, 0.0f, 0.0f };
	XMFLOAT3		m_Scale{ 0.1f, 0.1f, 0.1f };

	Model			m_Model;

	std::unique_ptr<TEXTURE>		m_TextureNormal;
	std::unique_ptr<TEXTURE>		m_TextureARM;

public:

	Tree();

	void Update();
	void Draw();

	void DrawChild(XMMATRIX parentWorld,int Level);
};

