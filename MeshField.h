#pragma once
class MeshField
{
private:
	XMFLOAT3 m_Position{ 0.0f,0.0f, 0.0f };
	XMFLOAT3 m_Rotation{ 0.0f,0.0f, 0.0f };
	XMFLOAT3 m_Scale{ 1.0f,1.0f, 1.0f };

	std::unique_ptr<VERTEX_BUFFER> m_VertexBuffer;
	std::unique_ptr<INDEX_BUFFER> m_IndexBuffer;

	std::unique_ptr<TEXTURE> m_TextureColor;
	std::unique_ptr<TEXTURE> m_TextureNormal;
	std::unique_ptr<TEXTURE> m_TextureARM;

	static const int FIELD_X = 256;
	static const int FIELD_Z = 256;

public:

	MeshField();

	void Update();
	void DrawShadow();
	void Draw();


};

