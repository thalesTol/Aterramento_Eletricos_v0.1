	
	
	
	display.setStatusBar( display.HiddenStatusBar )

	ead = require ("libEA")

	--ead.colocarPlanoDeFundo({cor = "preto"})
	ead.escolherOrientacao("deitado")

	local Telas = {}

	capa1 = {
		posicao = "topo",
		texto = "\nATERRAMENTOS ELÉTRICOS",
		subtitulo = "\n Luciano Martins Neto  \n12/2018 ",
		alinhamentoSub = "centro",
		tamanhoSubtitulo = 30,
		alinhamento = "meio", 
		tamanho = 50, 
		eNegrito = "sim",
		cor = {255,255,0}

		}
	imagem1 = { arquivo = "upload.png",zoom = "nao"}
	Telas[#Telas+1] = {titulo = capa1,imagem = imagem1} -- tela 1
	
	local VetorIndice = ead.criarIndicedeArquivo({arquivo = "indice.txt"})
	indice2 = {
		titulo = "\nATERRAMENTOS ELÉTRICOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice2} -- tela 2
	
	local VetorIndice0 = ead.criarIndicedeArquivo({arquivo = "indiceCap0.txt"})
	indice3 = {
		titulo = "\nATERRAMENTOS ELÉTRICOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice0,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice3} -- tela 3
	
	local VetorIndice1 = ead.criarIndicedeArquivo({arquivo = "indiceCap1.txt"})
	indice4 = {
		titulo = "\nCAPÍTULOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice1,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice4} -- tela 4
	
	ead.criarTelasImagens(
		Telas,
		{	
			numero = 122,
			posicao = "topo", 
			pasta = "Capitulo1", 
			zoom = "nao",
			extencao = "jpg",
			naoAvancarAudio = {},
			
			ImagensAnimacao = {20,79},
			VetorAnimacao = {"Cap1Anim1","Cap1Anim1"},
			VetorTempoPorAnimacao = {150,150},
			VetorSomAnimacao = {"raio.wav","raio.wav"},
			NumeroImagensAnimacao = 45,
			ExtensaoImagensAnimacao = "BMP"
		}
	)
	local VetorIndice2 = ead.criarIndicedeArquivo({arquivo = "indiceCap2.txt"})
	indice126 = {
		titulo = "\nATERRAMENTOS ELÉTRICOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice2,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice126} -- tela 126
	
	local VetorIndice3 = ead.criarIndicedeArquivo({arquivo = "indiceCap3.txt"})
	indice127 = {
		titulo = "\nCAPÍTULOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice3,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice127} -- tela 4
	
	local VetorIndice4 = ead.criarIndicedeArquivo({arquivo = "indiceCap4.txt"})
	indice128 = {
		titulo = "\nCAPÍTULOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice4,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice128} -- tela 4
	
	local VetorIndice5 = ead.criarIndicedeArquivo({arquivo = "indiceCap5.txt"})
	indice129 = {
		titulo = "\nCAPÍTULOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice5,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice129} -- tela 4
	
	local VetorIndice6 = ead.criarIndicedeArquivo({arquivo = "indiceCap6.txt"})
	indice130 = {
		titulo = "\nCAPÍTULOS",
		alinhamento = "centro",
		tamanhoTitulo = 40,
		cor = {255,255,255},
		eNegrito = "sim",
		vetorTitulos = VetorIndice6,
		corTexto = {255,255,255},
		tamanhoTexto = 20,
		alinhamentoTexto = "esquerda",
		
	}
	Telas[#Telas+1] = {indiceManual = indice130} -- tela 4

	ead.criarCurso(Telas,1)
	INTERFACE = ead.criarBotaoIndice({arquivo = "botaoRecomecarUp.png",
									fundoDown = "botaoRecomecarDown2.png",
									altura = 40,
									comprimento = 110,
									posicaoY = "topo",
									posicaoX = "esquerda"},
									Telas)
	--INTERFACE.rotation = 90
	--INTERFACE.x = 720;INTERFACE.y = display.contentHeight/2 - 270