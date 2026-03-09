

--IMPORTS
display.setStatusBar( display.HiddenStatusBar )
local widget = require "widget";
textoFinalIndice = {}
indicePaginas = {}
LimiteTelaIndice = 0
local W = display.contentWidth;
local H = display.contentHeight;
larguraTela = W
alturaTela = H
local M = {}
local paginaAtual = 1
local toqueHabilitado = true
local TemUmaImagem = {}
TemUmaImagem[1] = 0
PlanoDeFundoLibEA = "preto"
local GRUPOPLANODEFUNDO = display.newGroup()
--local Interfacexx = display.newGroup()
local GRUPOGERAL = display.newGroup()
local GRUPOSOM = display.newGroup()
GRUPOSOM.tipo = "som"
local jacliquei = false

--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
local travarOrientacaoLado = false
local numeroPaginas = true
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!


-- Add touch listener to background image

--------------------------------------------------------------------------
--	CRIAR CURSO															--
--	Funcao responsavel por criar o Curso personalizado					--
--  de acordo com as telas fornecidas e a pagina que 					-- 
--  apresentara a tela na ordem do valor da pagina						--
--  ATRIBUTOS: telas[imagem,imagens,botao,som,video,animacao],pagina 	--
--------------------------------------------------------------------------
	-- FUNÇÃO AUXILIAR GIRA TELA --
		function girarTelaOrientacao(grupo)
			print(grupo.anchorX)
			print(grupo.anchorY)
			if system.orientation == "landscapeLeft" then
				if grupo.width then
					grupo.rotation = 270
					grupo.xScale = 1.5
					grupo.yScale = 1.5
					grupo.y = display.contentHeight/2 + (grupo.width/2)*1.5
					grupo.x = 0
				end
				grupo.tipo = "landscapeLeft"
				print("\n\nLEFT\n\n")
			elseif system.orientation == "landscapeRight" then
				if system.getInfo( "platform" ) == "win32" then--win32
					if grupo.width then
						grupo.rotation = 0
						grupo.y = 0 -- (grupo.width/2) 
						grupo.x = 0
					end
					grupo.tipo = "landscapeRight"
					print("\n\nRIGHT\n\n")
				else
					if grupo.width then
						grupo.rotation = 90
						grupo.xScale = 1.5
						grupo.yScale = 1.5
						grupo.y = display.contentHeight/2 - (grupo.width/2)*1.5
						grupo.x = W
					end
					grupo.tipo = "landscapeRight"
					print("\n\nRIGHT\n\n")
				end
			elseif system.orientation == "portrait" then
				if grupo.width then
					grupo.rotation = 0
					grupo.xScale = 1
					grupo.yScale = 1
					grupo.x = 0
					grupo.y = 0
				end
				grupo.tipo = "portrait"
				print("\n\nPORTRAIT\n\n")
			end
		end
	-- FUNÇÃO AUXILIAR DE AUMENTAR TEXTOS --
		local function botaoDeAumentarfunc(evento)
			local botaoDeAumentar = display.newImageRect("fontChange.png",150,75)
			botaoDeAumentar.x = evento.x; botaoDeAumentar.y = evento.y
			grupoTexto:insert(botaoDeAumentar)
			if botaoDeAumentar.y + botaoDeAumentar.height < 0 then
				botaoDeAumentar.y = 80
			end
			if botaoDeAumentar.x + botaoDeAumentar.width > W then
				botaoDeAumentar.x = evento.x-80
			end
			return botaoDeAumentar
		end
	-- FUNÇÃO AUXILIAR Zoom Imagens
		system.activate( "multitouch" )
		function calculateDelta( previousTouches, event )

			local id, touch = next( previousTouches )
			if ( event.id == id ) then
				id, touch = next( previousTouches, id )
				assert( id ~= event.id )
			end

			local dx = touch.x - event.x
			local dy = touch.y - event.y
			return dx, dy
		end
		
		function ZOOMZOOMZOOM( event )

			local result = true
			local phase = event.phase
			local previousTouches = event.target.previousTouches
			local numTotalTouches = 1

			if previousTouches then
				-- Add in total from "previousTouches", subtracting 1 if event is already in the array
				numTotalTouches = numTotalTouches + event.target.numPreviousTouches
				if previousTouches[event.id] then
					numTotalTouches = numTotalTouches - 1
				end
			end

			if ( "began" == phase ) then
				toqueY = event.y
				targetY = event.target.y
				toqueX = event.x
				targetX = event.target.x
				-- Set touch focus on first "began" event
				if not event.target.isFocus then
					display.currentStage:setFocus( event.target )
					event.target.isFocus = true
					-- Reset "previousTouches"
					previousTouches = {}
					event.target.previousTouches = previousTouches
					event.target.numPreviousTouches = 0
				elseif not event.target.distance then
					local dx, dy
					if previousTouches and ( numTotalTouches ) >= 2 then
						dx, dy = calculateDelta( previousTouches, event )
					end
					-- Initialize the distance between two touches
					if ( dx and dy ) then
						local d = math.sqrt( dx*dx + dy*dy )
						if ( d > 0 ) then
							event.target.distance = d
							event.target.xScaleOriginal = event.target.xScale
							event.target.yScaleOriginal = event.target.yScale
							--print( "Distance: " .. self.distance )
						end
					end
				end

				if not previousTouches[event.id] then
					event.target.numPreviousTouches = event.target.numPreviousTouches + 1
				end
				previousTouches[event.id] = event
					
			-- If image is already in touch focus, handle other phases
			elseif event.target.isFocus then

				-- Handle touch moved phase
				if ( "moved" == phase ) then
					
					if event.target.distance then
						local dx, dy
						-- Must be at least 2 touches remaining to pinch/zoom
						if ( previousTouches and numTotalTouches >= 2 ) then
							dx, dy = calculateDelta( previousTouches, event )
						end

						if ( dx and dy ) then
							local newDistance = math.sqrt( dx*dx + dy*dy )
							local scale = newDistance / event.target.distance
							--print( "newDistance(" ..newDistance .. ") / distance(" .. self.distance .. ") = scale("..  scale ..")" )
							if ( scale > 0 ) then
								event.target.xScale = event.target.xScaleOriginal * scale
								event.target.yScale = event.target.yScaleOriginal * scale
							end
						end
					else
						event.target.y = event.y - toqueY + targetY
						event.target.x = event.x - toqueX + targetX
					end

					if not previousTouches[event.id] then
						event.target.numPreviousTouches = event.target.numPreviousTouches + 1
					end
					previousTouches[event.id] = event
					--event.target.y = event.y - toqueY + targetY
					--event.target.x = event.x - toqueX + targetX
				-- Handle touch ended and/or cancelled phases
				elseif ( "ended" == phase or "cancelled" == phase ) then
					if previousTouches[event.id] then
						event.target.numPreviousTouches = event.target.numPreviousTouches - 1
						previousTouches[event.id] = nil
					end

					if ( #previousTouches > 0 ) then
						event.target.distance = nil
					else
						-- Since "previousTouches" is empty, no more fingers are touching the screen
						-- Thus, reset touch focus (remove from image)
						display.currentStage:setFocus( nil )
						event.target.isFocus = false
						event.target.distance = nil
						event.target.xScaleOriginal = nil
						event.target.yScaleOriginal = nil
						-- Reset array
						event.target.previousTouches = nil
						event.target.numPreviousTouches = nil
					end
				end
			end
		return result
	end
	--	--	--	--	 FIM 	--	--	--	--



local function criarCursoAux(telas, pagina)
	Runtime:removeEventListener("orientation",function() girarTelaOrientacao() end)
    local i = pagina;	
	textoFinalIndice = {}
	indicePaginas = {}
	LimiteTelaIndice = 1280
	print("TELA: "..i)
    --remover atributos anteriores
    if(som ~= nil) then
        audio.stop(som[3])
		som[2]:removeSelf()
		som[1]:removeSelf()
		som = nil
    end
	if(html ~= nil) then
		html:removeSelf()
		html=nil
	end
    if(imagem ~= nil) then
        imagem:removeSelf()
        imagem=nil
    end
    if(imagens ~= nil) then
        for ims=1, #imagens do
            imagens[ims]:removeSelf()
        end
        imagens = {}
    end
    if(botao ~= nil) then
        botao:removeSelf()  
        botao=nil  
    end
    if(texto ~= nil) then
		if texto.botaoDeAumentar then
			texto.botaoDeAumentar:removeSelf()
			texto.botaoDeAumentar = nil
			jacliquei = false
        end
		texto:removeSelf()
        texto=nil
    end
	if(titulo ~= nil) then
		titulo:removeSelf()
        titulo=nil
    end
	if(exercicio ~= nil) then
		for exe=1, #exercicio[1] do
			exercicio[1][exe]:removeSelf()
		end
		exercicio[1] = {}
		exercicio[2]:removeSelf()
		exercicio[3]:removeSelf()
		exercicio[4]:removeSelf()
        exercicio = {}
		exercicio = nil
	end
	if(video ~= nil) then
		if video.tipo == "incorporado"--[[ or video.tipo == "local"]]then
			if video.timer then
				timer.cancel(video.timer)
				video.timer = nil
			end
			video:removeSelf()
			video = nil
		else
			if video.url then
			else
				video:removeSelf()
				video = nil
			end
		end
	end
	if(indiceTexto ~= nil) then
        indiceTexto:removeSelf()
        indiceTexto=nil
    end
	if(indiceImagem ~= nil) then
        indiceImagem:removeSelf()
        indiceImagem=nil
    end
	if(indiceManual ~= nil) then
		print(indiceManual)
        indiceManual:removeSelf()
        indiceManual=nil
    end
	if(inicio ~= nil) then
        inicio:removeSelf()
        inicio=nil
    end
	if(animacao ~= nil) then
        if animacao.timer then
			for i = 1,#animacao.timer do
				--animacao.tempoCancelado = true
				if animacao.timer[i] then
					timer.cancel( animacao.timer[i] )
				end
			end
			animacao.timer = nil
		end
		media.stopSound()
        animacao:removeSelf()
        animacao=nil
    end
	if(botoes ~= nil) then
		for bot=1, #botoes do
            botoes[bot]:removeSelf()
        end 
        botoes={}
    end
    if(textos ~= nil) then
        for txt=1, #textos do
			if textos[txt].botaoDeAumentar then
				textos[txt].botaoDeAumentar:removeSelf()
				textos[txt].botaoDeAumentar = nil
				jacliquei = false
			end
            textos[txt]:removeSelf()
        end
        textos = {}
    end
	if(titulos ~= nil) then
        for txt=1, #titulos do
            titulos[txt]:removeSelf()
        end
        titulos = {}
    end
	 if(botoes ~= nil) then
		for bot=1, #botoes do
			botoes[bot]:removeSelf()
		end
		botoes=nil  
    end
    if(enunciado ~= nil) then
        enunciado:removeSelf()
        enunciado=nil
    end
    if(questoes ~= nil) then
    	for q=1, #questoes do
            questoes[q]:removeSelf()
        end
        questoes = {}
    end
    if(textoVerificaQuestoes ~= nil) then
        textoVerificaQuestoes:removeSelf()
        textoVerificaQuestoes=nil
    end
    if(textoRespostas ~= nil) then
    	for t=1, #textoRespostas do
            textoRespostas[t]:removeSelf()
        end
        textoRespostas = {}
    end
	local function modificarLimiteTela(objeto)
		if objeto.tamanho then
			local aux = objeto.tamanho
			if aux > LimiteTelaIndice then
				LimiteTelaIndice = aux
			end
		else
			local aux = objeto.y + objeto.height + 40
			if aux > LimiteTelaIndice then
				LimiteTelaIndice = aux
			end
		end
	end
	--verfica se tem imagem
	if telas[i] ~= nil then
		if(telas[i].imagem) then
			imagem = ead.colocarImagem(telas[i].imagem,telas[i])
			local function ZoomImagem(e)
				
				imagem.grupoZoom = display.newGroup()
				--print(e.target.zoom)
				local imagemoutra = telas[i].imagem.arquivo
				local telaPreta = display.newRect(0,0,W,H)
				telaPreta.anchorX = 0; telaPreta.anchorY = 0
				telaPreta.x = 0; telaPreta.y = 0
				telaPreta:setFillColor(0,0,0)
				telaPreta.alpha=0.7
				local imgFunc = display.newImage(imagemoutra,W/2,H/2)
				imgFunc.anchorX = .5; imgFunc.anchorY= .5
				imgFunc.x=W/2;imgFunc.y=H/2
				imagem.grupoZoom:insert(telaPreta)
				imagem.grupoZoom:insert(imgFunc)
				imagem:removeEventListener("tap",ZoomImagem)
				local texto = display.newText("Zoom Ativado",1,1,native.systemFont,50)
				texto.anchorX = 1; texto.anchorY = 1
				texto.x = W; texto.y = H
				texto:setFillColor(0,1,0)
				imagem.grupoZoom:insert(texto)
				local function dragImgFunc(event)
					if event.phase=="began"then
						display.currentStage:setFocus( event.target )
						event.target.isFocus = true
						toqueY = event.y
						targetY = event.target.y
						toqueX = event.x
						targetX = event.target.x
					elseif event.phase=="moved"then
						event.target.y = event.y - toqueY + targetY
						event.target.x = event.x - toqueX + targetX
					elseif event.phase=="ended"then
						display.currentStage:setFocus( nil )
						event.target.isFocus = false
					end
				end
				local function removerImgFunc()
					imagem.grupoZoom:removeEventListener("tap",removerImgFunc)
					imagem.grupoZoom:removeSelf()
					imagem:addEventListener("tap",ZoomImagem)
					print("\n\nremoveu Zoom\n\n")
					--imgFunc:removeSelf()
					--telaPreta:removeSelf()
					--grupoImgFunc.xScale = 1; grupoImgFunc.yScale = 1
					--grupoImgFunc.x=0;grupoImgFunc.y=0
					return true
				end
				print("\n\ncriou Zoom\n\n")
				imagem.grupoZoom:addEventListener("tap",function() return true; end)
				imagem.grupoZoom:addEventListener("tap",removerImgFunc)
				imgFunc:addEventListener("touch",ZOOMZOOMZOOM)
				--imgFunc:addEventListener("touch",dragImgFunc)
				--GRUPOGERAL:insert(imagem.grupoZoom)
				GRUPOGERAL.grupoZoom = imagem.grupoZoom
				--GRUPOGERAL.telaPreta = telaPreta
				--GRUPOINTERFACE:insert(imagem.grupoZoom)
				return true
			end
			if imagem.zoom == "sim" then
				imagem:addEventListener("tap",ZoomImagem)
			end
			GRUPOGERAL:insert(imagem)
			modificarLimiteTela(imagem)
		end
		if(telas[i].imagens) then
			imagens = {}
			for ims=1, #telas[i].imagens do
				imagens[ims] = ead.colocarImagem(telas[i].imagens[ims]) 
				GRUPOGERAL:insert(imagens[ims])
				modificarLimiteTela(imagens[ims])
			end        
		end
		-- verifica se tem html viewer
		if(telas[i].html) then
			html = ead.colocarHTML(telas[i].html)
			GRUPOGERAL:insert(html)
			modificarLimiteTela(html)
		end
		--verifica se tem som
		if(telas[i].som) then
			som = ead.colocarSom(telas[i].som,telas)
			GRUPOGERAL:insert(som[1])
			GRUPOGERAL:insert(som[2])
			--GRUPOSOM:insert(som[1])
			--GRUPOSOM:insert(som[2])
			modificarLimiteTela(som[2])
		end
		--verifica se tem video
		if(telas[i].video) then
			video = ead.colocarVideo(telas[i].video,telas)
			GRUPOGERAL:insert(video)
			modificarLimiteTela(video)
		end
		--verifica se tem botao
		if(telas[i].botao) then
			botao = ead.colocarBotao(telas[i].botao,telas)
			GRUPOGERAL:insert(botao)
			modificarLimiteTela(botao)
		end	
		--Verifica se tem animacao
		if(telas[i].animacao) then
			animacao = {}
			animacao = ead.colocarAnimacao(telas[i].animacao,telas)
			GRUPOGERAL:insert(animacao)
			modificarLimiteTela(animacao)		
		end 
		--Verifica se tem textos
		if(telas[i].texto) then
			if imagem then
				texto = ead.colocarTexto(telas[i].texto,imagem)
			else
				texto = ead.colocarTexto(telas[i].texto)
			end
			local function aumentaDiminuiFonte2(evento)
				if jacliquei == true then
					 if texto.botaoDeAumentar then
						texto.botaoDeAumentar:removeSelf()
						texto.botaoDeAumentar = nil
						jacliquei = false
					end
				else
					texto.botaoDeAumentar = botaoDeAumentarfunc(evento)
					jacliquei = true
					local function mudarFonte(e)
						if e.x >= (e.target.x) then
							local auxtamanho = telas[paginaAtual].texto.tamanho
							local auxsubtamanho = telas[paginaAtual].texto.subtituloTamanho
							telas[paginaAtual].texto.tamanho = auxtamanho + 5
							if telas[paginaAtual].texto.subtituloTamanho then
								telas[paginaAtual].texto.subtituloTamanho = auxsubtamanho + 5
							end
							criarCursoAux(telas, paginaAtual)
							e.target:removeSelf()
							return true
						elseif e.x < (e.target.x) then
							local auxtamanho = telas[paginaAtual].texto.tamanho
							local auxsubtamanho = telas[paginaAtual].texto.subtituloTamanho
							telas[paginaAtual].texto.tamanho = auxtamanho - 5
							if telas[paginaAtual].texto.subtituloTamanho then
								telas[paginaAtual].texto.subtituloTamanho = auxsubtamanho - 5
							end
							criarCursoAux(telas, paginaAtual)
							e.target:removeSelf()
							return true
						end
						return true
					end
					GRUPOGERAL:insert(texto.botaoDeAumentar)
					--GRUPOINTERFACE:insert(texto.botaoDeAumentar)
					texto.botaoDeAumentar:addEventListener("tap",mudarFonte)
				end
			end
			texto:addEventListener("tap",aumentaDiminuiFonte2)
			GRUPOGERAL:insert(texto)
			modificarLimiteTela(texto)
		end
		if(telas[i].titulo) then
			if imagem then
				titulo = ead.colocarTexto(telas[i].titulo,imagem)
			else
				titulo = ead.colocarTexto(telas[i].titulo)
			end
			GRUPOGERAL:insert(titulo)
			modificarLimiteTela(titulo)
		end
		
		if(telas[i].exercicio) then
			exercicio = {}
			exercicio[1] = {}
			exercicio[1],exercicio[2],exercicio[3],exercicio[4] = ead.criarExercicio(telas[i].exercicio)
			GRUPOGERAL:insert(exercicio[4])
			GRUPOGERAL:insert(exercicio[2])
			GRUPOGERAL:insert(exercicio[3])
			modificarLimiteTela(exercicio[3])
			for exe=1,#exercicio[1] do
				GRUPOGERAL:insert(exercicio[1][exe])
			end
			print(LimiteTelaIndice)
		end
		--Verifica se tem indice
		if(telas[i].indiceTexto) then
			indiceTexto = ead.colocarIndiceTexto(telas[i].indiceTexto,telas)
			--GRUPOGERAL:insert(indiceTexto)
			--modificarLimiteTela(indiceTexto)
		end
		if(telas[i].indiceImagem) then
			indiceImagem = ead.colocarIndiceImagem(telas[i].indiceImagem,telas)
			--GRUPOGERAL:insert(indiceImagem)
			--modificarLimiteTela(indiceImagem)
		end
		if(telas[i].indiceManual) then
			indiceManual = ead.colocarIndicePreMontado(telas[i].indiceManual,telas)
			GRUPOGERAL:insert(indiceManual)
			modificarLimiteTela(indiceManual)
			print(LimiteTelaIndice)
			print(LimiteTelaIndice)
			print(LimiteTelaIndice)
		end
		if(telas[i].inicio) then
			inicio = ead.criarIndiceIrPara(telas[i].inicio,telas)
		end
		if(telas[i].textos) then
			textos = {}
			for txt=1, #telas[i].textos do
				if imagem then
					textos[txt] = ead.colocarTexto(telas[i].textos[txt],imagem)
				else
					textos[txt] = ead.colocarTexto(telas[i].textos[txt])
				end
				local function aumentaDiminuiFonte2(evento)
					if jacliquei == true then
						 if textos[txt].botaoDeAumentar then
							textos[txt].botaoDeAumentar:removeSelf()
							textos[txt].botaoDeAumentar = nil
							jacliquei = false
						end
					else
						textos[txt].botaoDeAumentar = botaoDeAumentarfunc(evento)
						jacliquei = true
						local function mudarFonte(e)
							if e.x >= (e.target.x) then
								local auxtamanho = telas[paginaAtual].textos[txt].tamanho
								local auxsubtamanho = telas[paginaAtual].textos[txt].subtituloTamanho
								telas[paginaAtual].textos[txt].tamanho = auxtamanho + 5
								if telas[paginaAtual].textos[txt].subtitulo then
									telas[paginaAtual].textos[txt].subtituloTamanho = auxsubtamanho + 5
								end
								criarCursoAux(telas, paginaAtual)
								e.target:removeSelf()
								return true
							elseif e.x < (e.target.x) then
								local auxtamanho = telas[paginaAtual].textos[txt].tamanho
								local auxsubtamanho = telas[paginaAtual].textos[txt].subtituloTamanho
								telas[paginaAtual].textos[txt].tamanho = auxtamanho - 5
								if telas[paginaAtual].textos[txt].subtitulo then
									telas[paginaAtual].textos[txt].subtituloTamanho = auxsubtamanho - 5
								end
								criarCursoAux(telas, paginaAtual)
								e.target:removeSelf()
								return true
							end
							return true
						end
						GRUPOGERAL:insert(textos[txt].botaoDeAumentar)
						--GRUPOINTERFACE:insert(textos[txt].botaoDeAumentar)
						textos[txt].botaoDeAumentar:addEventListener("tap",mudarFonte)
					end
				end
				textos[txt]:addEventListener("tap",aumentaDiminuiFonte2)
				GRUPOGERAL:insert(textos[txt])
				modificarLimiteTela(textos[txt])
				--textos[txt] = ead.colocarTexto(telas[i].textos[txt],telas[i]) 
				--textos[txt]:addEventListener("tap",aumentaDiminuiFonte)
				--GRUPOGERAL:insert(textos[txt])
				--modificarLimiteTela(textos[txt])
			end        
		end
		if(telas[i].titulos) then
			titulos = {}
			for txt=1, #telas[i].titulos do
				if imagem then
					titulos[txt] = ead.colocarTexto(telas[i].titulos[txt],imagem)
				else
					titulos[txt] = ead.colocarTexto(telas[i].titulos[txt])
				end
				GRUPOGERAL:insert(titulos[txt])
				modificarLimiteTela(titulos[txt])
				--textos[txt] = ead.colocarTexto(telas[i].textos[txt],telas[i]) 
				--textos[txt]:addEventListener("tap",aumentaDiminuiFonte)
				--GRUPOGERAL:insert(textos[txt])
				--modificarLimiteTela(textos[txt])
			end        
		end
		if(telas[i].botoes) then
			botoes = {}
			for bot=1, #telas[i].botoes do
				botoes[bot] = ead.colocarBotao(telas[i].botoes[bot],telas)
				GRUPOGERAL:insert(botoes[bot])
				modificarLimiteTela(botoes[bot])
			end
		end	
		
		if(telas[i].questao) then
			enunciado, questoes, textoVerificaQuestoes, textoRespostas = ead.colocarQuestao(telas[i].questao)
			GRUPOGERAL:insert(enunciado)
			GRUPOGERAL:insert(questoes)
			GRUPOGERAL:insert(textoVerificaQuestoes)
			GRUPOGERAL:insert(textoRespostas)
			modificarLimiteTela(textoVerificaQuestoes)
			modificarLimiteTela(textoRespostas)
		end
		if travarOrientacaoLado == true then
			system.orientation = "landscapeRight";-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
			girarTelaOrientacao(GRUPOGERAL)-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
			girarTelaOrientacao(GRUPOSOM)-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
		else
			Runtime:addEventListener("orientation",function() girarTelaOrientacao(GRUPOGERAL) end)-- arrumar!!!!!!!!!!!!!!!!!!!!!!!!!
			Runtime:addEventListener("orientation",function() girarTelaOrientacao(GRUPOSOM) end)-- arrumar!!!!!!!!!!!!!!!!!!!!!!!!!
		end
		--GRUPOGERAL.anchorX=0;GRUPOGERAL.anchorY=0.5
		end
		--GrUpO:addEventListener( "touch", GrUpO )
end
M.criarCursoAux = criarCursoAux

--------------------------------------------------
--	FUNCOES AUXILIARES							--
--------------------------------------------------
local function naoVazio(s)
  return s ~= nil or s ~= ''
end

local function juntarListas(l1,l2)
    for i=1,#l2 do
        l1[#l1+1] = l2[i]
    end
    return l1
end

local function verificaAcaoBotao( acao ,telas)
	--if naoVazio(acao) then
	--if toqueHabilitado then
		if (acao=="iniciaPagina" and toqueHabilitado) then
			criarCursoAux(telas, paginaAtual)
			respostasfalsasAtivadas = false
		end
		if (acao=="iniciaCurso" and toqueHabilitado) then
			criarCursoAux(telas, 1)
			paginaAtual=1
		end
		print("verificando Ação do Botão")
		if (acao=="indice") then
			--[[for i =1,#telas do
				print("telas:" .. i)
				if telas[i].indiceImagem or telas[i].indiceTexto then
					print("telas com indice:" .. i)
					criarCursoAux(telas, i)
					paginaAtual=i
					return true
				end
			end]]
			criarCursoAux(telas, 2)
			paginaAtual=2
		end 
	--end
end
------------------------------------------------------------------
--	CRIAR INDICE APARTIR DE ARQUIVOS - auxiliar do indice Manual--
------------------------------------------------------------------
local function criarIndicedeArquivo(atributos)
	local function lerArquivoIndice()
		local vetor = {}
		local path = system.pathForFile( atributos.arquivo, system.ResourceDirectory )
		-- Open the file handle
		local file, errorString = io.open( path, "r+" )
		local xx=0
		local ignorar = true
		if not file then
			-- Error occurred; output the cause
			print( "File error: " .. errorString )
		else
			-- Output lines
			for line in file:lines() do
				--if ignorar == true then
				--else
					vetor[xx] = line
					xx = xx+1
				--end
				--ignorar = false
			end
			-- Close the file handle
			io.close( file )
		end
		for i=0,#vetor do
			local aux = vetor[i]
			vetor[i] = aux
		end
		
		file = nil
		return vetor
	end
	local VetorIndice = {}
	local vetorIndiceAux = lerArquivoIndice()
	for i = 1, #vetorIndiceAux do
		print(vetorIndiceAux[i])
		VetorIndice[i] = {}
		local aux = vetorIndiceAux[i]
		VetorIndice[i][1],VetorIndice[i][2],VetorIndice[i][3] = aux:match("([^,]+),([^,]+),([^,]+)")
		
		VetorIndice[i][1] = tostring(VetorIndice[i][1])
		VetorIndice[i][2] = tostring(VetorIndice[i][2])
		VetorIndice[i][3] = tonumber(VetorIndice[i][3])
	end
	return VetorIndice
end
M.criarIndicedeArquivo = criarIndicedeArquivo
------------------------------------------------------------------
--	COLOCAR INDICE	PRÉ FORMATADO								--
--	Funcao responsavel por colocar um indice					--
--  na tela com link interno para outras paginas 				--
--  do curso.				 									--
--  ATRIBUTOS: titulo,alinhamento,tamanhoTitulo, cor, eNegrito	--
--	titulo = "MÁQUINA ELÉTRICA DE INDUÇÃO",
--  vetorTitulos = 
--		{	titulo = {texto,pagina},
--			subtitulo = {texto,pagina},
--			titulo = {texto,pagina}			}
--	tamanhoTexto, alinhamentoTexto, corTexto					--
------------------------------------------------------------------
local function colocarIndicePreMontado(atributos,telas)
	print "Entrou na função indice"
	if naoVazio(atributos) then
		print "naoVazio(atributos)"
		local grupoIndice = display.newGroup()
		local optionsIndice = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = 30,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 40,
		    align = "center"
		}
		local options = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = H/2,
		    width = W-20,
		    height = 0,
		    font = native.systemFontBold,
		    fontSize = 40,
		    align = "center"
		}
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamento=='esquerda') then
			optionsIndice.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamento=='direita') then
			optionsIndice.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamento=='centro') then
			optionsIndice.align = "center"
		end
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamentoTexto=='esquerda') then
			options.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamentoTexto=='direita') then
			options.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamentoTexto=='centro') then
			options.align = "center"
		end
		if(atributos.titulo) then
			optionsIndice.text = atributos.titulo;
		end
		if(atributos.tamanhoTexto) then
			options.fontSize = atributos.tamanhoTexto;
		end
		if(atributos.tamanhoTitulo) then
			optionsIndice.fontSize = atributos.tamanhoTitulo;
		end
		if(atributos.eNegrito and atributos.eNegrito=='sim') then
			optionsIndice.font = native.systemFontBold;
		end
		titulodoIndice = display.newText( optionsIndice ) 
		titulodoIndice:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
		titulodoIndice.y = titulodoIndice.height/2 + 20
		grupoIndice:insert(titulodoIndice)
		if optionsIndice.align == "right" then
			local textinho = titulodoIndice.text
			titulodoIndice.text = textinho .. " "
		end
		print "Criou titulodoIndice"
		if(telas) then
			print "Existe .telas"
			print ("#telas = " .. #telas)	
		end
		function irParaPagina(e)
			paginaAtual = e.target.i
			criarCursoAux(telas, paginaAtual)
			criarCursoAux(telas, paginaAtual)
			print(paginaAtual)
			print(e.target.i)
			return true
		end
		for i=1,#atributos.vetorTitulos do -- só para controle
			
			if atributos.vetorTitulos[i][1] == "titulo" then
				print("Página para o  índice titulo =" .. atributos.vetorTitulos[i][2].. " ,pagina = ".. atributos.vetorTitulos[i][3] .. ", total =" .. #atributos.vetorTitulos)
				options.text = atributos.vetorTitulos[i][2]
				options.font = native.systemFontBold
				options.x = (W/2)+20
				options.width= W-20
			elseif atributos.vetorTitulos[i][1] == "subtitulo" then
				print("Página para o  índice subtitulo = " .. atributos.vetorTitulos[i][2].. " ,pagina = ".. atributos.vetorTitulos[i][3] .. ", total =" .. #atributos.vetorTitulos)
				options.text = atributos.vetorTitulos[i][2]
				options.font = native.systemFont
				options.x = (W/2)+20 + 50
				options.width = W-70
			elseif atributos.vetorTitulos[i][1] == "subtitulo2" then
				print("Página para o  índice subtitulo = " .. atributos.vetorTitulos[i][2].. " ,pagina = ".. atributos.vetorTitulos[i][3] .. ", total =" .. #atributos.vetorTitulos)
				options.text = atributos.vetorTitulos[i][2]
				options.font = native.systemFont
				options.x = (W/2)+20 + 50 + 50
				options.width = W-120
			end
			textoFinalIndice[i] = display.newText(options)
			textoFinalIndice[i].anchorY = 0
			textoFinalIndice[i]:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
			
			if i == 1 then
				textoFinalIndice[i].y = titulodoIndice.y+titulodoIndice.height/2+titulodoIndice.height/2 + 30
			else
				textoFinalIndice[i].y = textoFinalIndice[i-1].y+textoFinalIndice[i-1].height + 30
			end
			--textoFinalIndice[i].text = telas[indicePaginas[i]].indiceTextoLink
			--print ("textoFinalIndice[i].text = " .. textoFinalIndice[i].text)
			--local textinho = textoFinalIndice[i].text
			--textoFinalIndice[i].text = textinho .. " - p." ..indicePaginas[i]
			if options.align == "right" then
				local textinho = textoFinalIndice[i].text
				textoFinalIndice[i].text = textinho .. " "
			end
			if atributos.telasNaoNumeradas then
				textoFinalIndice[i].i = atributos.vetorTitulos[i][3] + atributos.telasNaoNumeradas
			else
				textoFinalIndice[i].i = atributos.vetorTitulos[i][3]
			end
			grupoIndice:insert(textoFinalIndice[i])
			textoFinalIndice[i]:addEventListener("tap", irParaPagina)
			if PlanoDeFundoLibEA == "preto" then
				textoFinalIndice[i]:setFillColor(1,1,1);
			end
			if(atributos.corTexto) then
				local red = atributos.corTexto[1]/255; local green = atributos.corTexto[2]/255; local blue = atributos.corTexto[3]/255
				textoFinalIndice[i]:setFillColor(red,green,blue);
			end
			local auxiliar = textoFinalIndice[i].y + textoFinalIndice[i].height
			--if auxiliar > 1280 then
			--	LimiteTelaIndice = auxiliar
			--end
		end
		if PlanoDeFundoLibEA == "preto" then
			if atributos.titulo then
				titulodoIndice:setFillColor(1,1,1);
			end
		end
		if(atributos.cor) then
			local r = atributos.cor[1]/255; local g = atributos.cor[2]/255; local b = atributos.cor[3]/255
			if atributos.titulo then
				titulodoIndice:setFillColor(r,g,b);
			end
		end
		local aux = grupoIndice.y + grupoIndice.height*1.35 + 40
		print(grupoIndice.height)
		print(grupoIndice.height)
		print(grupoIndice.height)
		if aux > LimiteTelaIndice then
			LimiteTelaIndice = aux
		end
		print ("titulodoIndice.text = " .. titulodoIndice.text)
		--[[local telaMovedora = display.newRect(0,0,0,0)
		telaMovedora.width = W;telaMovedora.height = 5*H
		telaMovedora.x = W/2;telaMovedora.y = H/2
		telaMovedora:setFillColor(1,0,0)
		telaMovedora.alpha = 0; telaMovedora.isHitTestable = true
		grupoIndice:insert(telaMovedora)
		function MoverATela(e)
			if e.phase == "began" then
				toqueY = e.y
				targetY = e.target.y
			end
			if e.phase == "moved" then
				toqueHabilitado = false
				e.target.y = e.y - toqueY + targetY
				if e.target.y > 0 then
					e.target.y = 0
				end
				if e.target.y < -LimiteTelaIndice +1280 then
					e.target.y = -LimiteTelaIndice +1280
				end
			end
			if e.phase == "ended" then
				toqueHabilitado = true
			end
			return true
		end]]
		--[[local function MoverATela(e)
					if e.phase == "began" then
						toqueY = e.y
						targetY = e.target.y
					end
					if e.phase == "moved" then
						toqueHabilitado = false
						--e.target.y = -e.x + (toqueY+targetY)
						e.target.x = e.y - toqueY + targetY
						if e.target.y > 0 then
							e.target.y = 0
						end
						if e.target.y < -LimiteTelaIndice +360 then
							e.target.y = -LimiteTelaIndice +360
						end
					end
					if e.phase == "ended" then
						toqueHabilitado = true
					end
					return true
				end]]
		--grupoIndice:addEventListener("touch",MoverATela)
		--botao direito novo
		--[[local botaoDireito2 = display.newRect(0,0,W/4,7*H)
		botaoDireito2:setFillColor(0,0,0)
		botaoDireito2.anchorY = 0
		botaoDireito2.x = W - (botaoDireito2.width/2); botaoDireito2.y = 0;
		botaoDireito2.isVisible = false
		botaoDireito2.isHitTestable = true
		botaoDireito2.alpha = 0.05

		local function passarPaginaDireita2(e)
			print("PAGINA: "..paginaAtual)
			if(paginaAtual<#telas and toqueHabilitado) then
				if TemUmaImagem[1] then
					TemUmaImagem[2] = 0
					TemUmaImagem[3] = 0
					TemUmaImagem[4] = 0
					TemUmaImagem[5] = 0
					TemUmaImagem[1] = 0
				end
				paginaAtual=paginaAtual+1
				print("foi para: "..paginaAtual.." de "..#telas)
				criarCursoAux(telas, paginaAtual)
				
			end
			return true
		end
		botaoDireito2:addEventListener("tap",passarPaginaDireita2)
		grupoIndice:insert(botaoDireito2)]]
		--girarTelaOrientacao(grupoIndice)
		--Runtime:addEventListener("orientation",function() girarTelaOrientacao(grupoIndice) end)
		return grupoIndice
	end
	
end
M.colocarIndicePreMontado = colocarIndicePreMontado		
------------------------------------------------------------------
--	COLOCAR INDICE	TEXTO										--
--	Funcao responsavel por colocar um indice					--
--  na tela com link interno para outras paginas 				--
--  do curso.				 									--
--  ATRIBUTOS: titulo,alinhamento,tamanhoTitulo, cor, eNegrito	--
--	tamanhoTexto, alinhamentoTexto, corTexto					--
-- PARA ACRESCENTAR: indiceTextoLink = "Text Mind"	 			--
------------------------------------------------------------------
local function colocarIndiceTexto(atributos,telas)
	print "Entrou na função indice"
	if naoVazio(atributos) then
		print "naoVazio(atributos)"
		local grupoIndice = display.newGroup()
		local optionsIndice = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = 30,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 40,
		    align = "center"
		}
		local options = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = H/2,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 40,
		    align = "center"
		}
		
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamento=='esquerda') then
			optionsIndice.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamento=='direita') then
			optionsIndice.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamento=='meio') then
			optionsIndice.align = "center"
		end
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamentoTexto=='esquerda') then
			options.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamentoTexto=='direita') then
			options.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamentoTexto=='meio') then
			options.align = "center"
		end
		if(atributos.titulo) then
			optionsIndice.text = atributos.titulo;
		end
		if(atributos.tamanhoTexto) then
			options.fontSize = atributos.tamanhoTexto;
		end
		if(atributos.tamanhoTitulo) then
			optionsIndice.fontSize = atributos.tamanhoTitulo;
		end
		if(atributos.eNegrito and atributos.eNegrito=='sim') then
			optionsIndice.font = native.systemFontBold;
		end
		titulodoIndice = display.newText( optionsIndice ) 
		titulodoIndice:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
		titulodoIndice.y = titulodoIndice.height/2 + 20
		grupoIndice:insert(titulodoIndice)
		if optionsIndice.align == "right" then
			local textinho = titulodoIndice.text
			titulodoIndice.text = textinho .. " "
		end
		print "Criou titulodoIndice"
		if(telas) then
			print "Existe .telas"
			for i=1,#telas do
				print ("#telas = " .. #telas)
				if telas[i].indiceTextoLink then
					if i ~= PaginaAtual then
						print (telas[i].indiceTextoLink)
						print ("telas[i].linkInterno  = " .. (telas[i].indiceTextoLink) )
						if indicePaginas[1] == nil then
							indicePaginas[1] = i
						else
							indicePaginas[#indicePaginas+1] = i -- guarda as paginas que vão ter indice
						end	
					end
				end
			end		
		end
		function irParaPagina(e)
			print(e.target.ii)
			ead.criarCursoAux(telas,e.target.i)
			paginaAtual = e.target.i
			return true
		end
		for i=1,#indicePaginas do -- só para controle
			print("Página para o  índice = " .. indicePaginas[i] .. ", total =" .. #indicePaginas)
			textoFinalIndice[i] = display.newText(options)
			textoFinalIndice[i].anchorY = 0
			textoFinalIndice[i]:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
			if i == 1 then
				textoFinalIndice[i].y = titulodoIndice.y+titulodoIndice.height/2+titulodoIndice.height/2 + 30
			else
				textoFinalIndice[i].y = textoFinalIndice[i-1].y+textoFinalIndice[i-1].height + 30
			end
			textoFinalIndice[i].text = telas[indicePaginas[i]].indiceTextoLink
			print ("textoFinalIndice[i].text = " .. textoFinalIndice[i].text)
			local textinho = textoFinalIndice[i].text
			textoFinalIndice[i].text = textinho .. " - p." ..indicePaginas[i]
			if options.align == "right" then
				local textinho = textoFinalIndice[i].text
				textoFinalIndice[i].text = textinho .. " "
			end
			textoFinalIndice[i].i = indicePaginas[i]
			grupoIndice:insert(textoFinalIndice[i])
			textoFinalIndice[i]:addEventListener("tap", irParaPagina)
			if PlanoDeFundoLibEA == "preto" then
				textoFinalIndice[i]:setFillColor(1,1,1);
			end
			if(atributos.corTexto) then
				local red = atributos.corTexto[1]/255; local green = atributos.corTexto[2]/255; local blue = atributos.corTexto[3]/255
				textoFinalIndice[i]:setFillColor(red,green,blue);
			end
			local auxiliar = textoFinalIndice[i].y + textoFinalIndice[i].height
			if auxiliar > 1280 then
				LimiteTelaIndice = auxiliar
			end
		end
		if PlanoDeFundoLibEA == "preto" then
			if atributos.titulo then
				titulodoIndice:setFillColor(1,1,1);
			end
		end
		if(atributos.cor) then
			local r = atributos.cor[1]/255; local g = atributos.cor[2]/255; local b = atributos.cor[3]/255
			if atributos.titulo then
				titulodoIndice:setFillColor(r,g,b);
			end
		end
		print ("titulodoIndice.text = " .. titulodoIndice.text)
		local telaMovedora = display.newRect(0,0,0,0)
		telaMovedora.width = W;telaMovedora.height = 5*H
		telaMovedora.x = W/2;telaMovedora.y = H/2
		telaMovedora:setFillColor(1,0,0)
		telaMovedora.alpha = 0; telaMovedora.isHitTestable = true
		grupoIndice:insert(telaMovedora)
		--[[function MoverATela(e)
			if e.phase == "began" then
				toqueY = e.y
				targetY = e.target.y
			end
			if e.phase == "moved" then
				toqueHabilitado = false
				e.target.y = e.y - toqueY + targetY
				if e.target.y > 0 then
					e.target.y = 0
				end
				if e.target.y < -LimiteTelaIndice +1280 then
					e.target.y = -LimiteTelaIndice +1280
				end
			end
			if e.phase == "ended" then
				toqueHabilitado = true
			end
			return true
		end]]
		
		local function MoverATela(e)
				if system.getInfo( "platform" ) == "win32" then--win32
					if e.phase == "began" then
						if GRUPOGERAL.tipo == "landscapeLeft" or GRUPOGERAL.tipo == "landscapeRight" then
							toqueY = e.x
							targetY = e.target.x
						else
							toqueY = e.y
							targetY = e.target.y
						end
					end
					if e.phase == "moved" then
						toqueHabilitado = false
						if GRUPOGERAL.tipo == "landscapeLeft" then
							e.target.x = e.x - toqueY + targetY
							if e.target.x > 0 then
								e.target.x = 0
							end
							if e.target.x < -LimiteTelaIndice*1.5 +720 then
								e.target.x = -LimiteTelaIndice*1.5 +720
							end
						elseif GRUPOGERAL.tipo == "landscapeRight" then
							e.target.x = e.x - toqueY + targetY
							if e.target.x < 720 then
								e.target.x = 720
							end
							if e.target.x > LimiteTelaIndice*1.5 then
								e.target.x = LimiteTelaIndice*1.5
							end
						else
							e.target.y = e.y - toqueY + targetY
							if e.target.y > 0 then
								e.target.y = 0
							end
							if e.target.y < -LimiteTelaIndice +1280 then
								e.target.y = -LimiteTelaIndice +1280
							end
						end
					end
					if e.phase == "ended" then
						toqueHabilitado = true
					end
					return true
				else
					if e.phase == "began" then
						if GRUPOGERAL.tipo == "landscapeLeft" or GRUPOGERAL.tipo == "landscapeRight" then
							toqueY = e.x
							targetY = e.target.x
						else
							toqueY = e.y
							targetY = e.target.y
						end
					end
					if e.phase == "moved" then
						toqueHabilitado = false
						if GRUPOGERAL.tipo == "landscapeLeft" then
							e.target.x = e.x - toqueY + targetY
							if e.target.x > 0 then
								e.target.x = 0
							end
							if e.target.x < -LimiteTelaIndice*1.5 then
								e.target.x = -LimiteTelaIndice*1.5
							end
						elseif GRUPOGERAL.tipo == "landscapeRight" then
							e.target.x = e.x - toqueY + targetY
							if e.target.x < 720 then
								e.target.x = 720
							end
							if e.target.x > LimiteTelaIndice*1.5  then
								e.target.x = LimiteTelaIndice*1.5 
							end
						else
							e.target.y = e.y - toqueY + targetY
							if e.target.y > 0 then
								e.target.y = 0
							end
							if e.target.y < -LimiteTelaIndice +1280 then
								e.target.y = -LimiteTelaIndice +1280
							end
						end
					end
					if e.phase == "ended" then
						toqueHabilitado = true
					end
					return true
				end
		end
		grupoIndice:addEventListener("touch",MoverATela)
		--botao direito novo
		--[[local botaoDireito2 = display.newRect(0,0,W/4,7*H)
		botaoDireito2:setFillColor(0,0,0)
		botaoDireito2.anchorY = 0
		botaoDireito2.x = W - (botaoDireito2.width/2); botaoDireito2.y = 0;
		botaoDireito2.isVisible = false
		botaoDireito2.isHitTestable = true
		botaoDireito2.alpha = 0.05

		local function passarPaginaDireita2(e)
			print("PAGINA: "..paginaAtual)
			if(paginaAtual<#telas and toqueHabilitado) then
				if TemUmaImagem[1] then
					TemUmaImagem[2] = 0
					TemUmaImagem[3] = 0
					TemUmaImagem[4] = 0
					TemUmaImagem[5] = 0
					TemUmaImagem[1] = 0
				end
				paginaAtual=paginaAtual+1
				print("foi para: "..paginaAtual.." de "..#telas)
				criarCursoAux(telas, paginaAtual)
				
			end
			return true
		end
		botaoDireito2:addEventListener("tap",passarPaginaDireita2)
		grupoIndice:insert(botaoDireito2)]]
		grupoIndice:insert(telaMovedora)
		girarTelaOrientacao(grupoIndice)
		Runtime:addEventListener("orientation",function() girarTelaOrientacao(grupoIndice) end)
		return grupoIndice
	end
	
end
M.colocarIndiceTexto = colocarIndiceTexto
------------------------------------------------------------------
--	COLOCAR INDICE	IMAGEM										--
--	Funcao responsavel por colocar um indice					--
--  na tela com link interno para outras paginas 				--
--  do curso.				 									--
--  ATRIBUTOS: arquivo,alinhamento,altura, comprimento,			--
-- PARA ACRESCENTAR: indiceImagemLink = "Text Mind"				--
------------------------------------------------------------------
local function colocarIndiceImagem(atributos,telas)
	print "Entrou na função indice"
	if naoVazio(atributos) then
		print "naoVazio(atributos)"
		local grupoIndice = display.newGroup()
		local optionsIndice = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = 30,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 40,
		    align = "center"
		}
		
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamento=='esquerda') then
			optionsIndice.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamento=='direita') then
			optionsIndice.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamento=='meio') then
			optionsIndice.align = "center"
		end
		if(atributos.titulo) then
			optionsIndice.text = atributos.titulo;
		end
		if(atributos.tamanhoTitulo) then
			optionsIndice.fontSize = atributos.tamanhoTitulo;
		end
		if(atributos.eNegrito and atributos.eNegrito=='sim') then
			optionsIndice.font = native.systemFontBold;
		end
		
		titulodoIndice = display.newText( optionsIndice ) 
		titulodoIndice:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
		titulodoIndice.y = titulodoIndice.height/2 + 20
		grupoIndice:insert(titulodoIndice)
		if optionsIndice.align == "right" then
			local textinho = titulodoIndice.text
			titulodoIndice.text = textinho .. " "
		end
		print "Criou titulodoIndice"
		if(telas) then
			print "Existe .telas"
			for i=1,#telas do
				print ("#telas = " .. #telas)
				if telas[i].indiceImagemLink then
					if i ~= PaginaAtual then
						print (telas[i].indiceImagemLink)
						print ("telas[i].linkInterno  = " .. (telas[i].indiceImagemLink) )
						if indicePaginas[1] == nil then
							indicePaginas[1] = i
						else
							indicePaginas[#indicePaginas+1] = i -- guarda as paginas que vão ter indice
						end	
					end
				end
			end		
		end
		function irParaPagina(e)
			print(e.target.ii)
			ead.criarCurso(telas,e.target.i)
			return true
		end
		local options = 
		{
		    x = W/2,
		    y = H/2,
		    width = W/2,
		    height = 200
		}
		if(atributos.altura) then
			options.height = atributos.altura;
		end
		if(atributos.comprimento) then
			options.width = atributos.comprimento;
		end
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamentoImagem=='direita') then
			options.x = W - options.width/2
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamentoImagem=='esquerda') then
			options.x =  options.width/2
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamentoImagem=='meio') then
			options.x = W/2
		end
		for i=1,#indicePaginas do -- só para controle
			print("Página para o  índice = " .. indicePaginas[i] .. ", total =" .. #indicePaginas)
			textoFinalIndice[i] = display.newImageRect(telas[indicePaginas[i]].indiceImagemLink,10,10)
			textoFinalIndice[i].anchorX = 0.5; textoFinalIndice[i].anchorY = 0.5
			textoFinalIndice[i].x = options.x
			textoFinalIndice[i].width = options.width
			textoFinalIndice[i].height = options.height
			if i == 1 then
				textoFinalIndice[i].y = titulodoIndice.y+titulodoIndice.height/2+titulodoIndice.height/2 + 30
			else
				textoFinalIndice[i].y = textoFinalIndice[i-1].y+textoFinalIndice[i-1].height + 30
			end
			--textoFinalIndice[i].text = telas[indicePaginas[i]].indiceTextoLink
			textoFinalIndice[i].i = indicePaginas[i]
			grupoIndice:insert(textoFinalIndice[i])
			textoFinalIndice[i]:addEventListener("tap", irParaPagina)
			local auxiliar = textoFinalIndice[i].y + textoFinalIndice[i].height
			if auxiliar > 1280 then
				LimiteTelaIndice = auxiliar
			elseif auxiliar > 720 and (GRUPOGERAL.tipo == "landscapeLeft" or GRUPOGERAL.tipo == "landscapeRight") then
				LimiteTelaIndice = textoFinalIndice[i].x + textoFinalIndice[i].width
			end
		end
		if PlanoDeFundoLibEA == "preto" then
			if atributos.titulo then
				titulodoIndice:setFillColor(1,1,1);
			end
		end
		if(atributos.cor) then
			local r = atributos.cor[1]/255; local g = atributos.cor[2]/255; local b = atributos.cor[3]/255
			if atributos.titulo then
				titulodoIndice:setFillColor(r,g,b);
			end
		end
		print ("titulodoIndice.text = " .. titulodoIndice.text)
		local telaMovedora = display.newRect(0,0,0,0)
		telaMovedora.width = W;telaMovedora.height = 5*H
		telaMovedora.x = W/2;telaMovedora.y = H/2
		telaMovedora:setFillColor(1,0,0)
		telaMovedora.alpha = 0; telaMovedora.isHitTestable = true
		grupoIndice:insert(telaMovedora)
		function MoverATela(e)
			local toqueY
			local targetY
			if e.phase == "began" then
				toqueY = e.y
				targetY = e.target.y
			end
			if e.phase == "moved" then
				toqueHabilitado = false
				e.target.y = e.y - toqueY + targetY
				if e.target.y > 0 then
					e.target.y = 0
				end
				if e.target.y < -LimiteTelaIndice +1280 then
					e.target.y = -LimiteTelaIndice +1280
				end
			end
			if e.phase == "ended" then
				toqueHabilitado = true
			end
			return true
		end
		grupoIndice:addEventListener("touch",MoverATela)
		return grupoIndice
	end
end
M.colocarIndiceImagem = colocarIndiceImagem
----------------------------------------------------------
--	COLOCAR IMAGEM										--
--	Funcao responsavel por colocar uma imagem			--
--  na tela, podendo ser tela inteira					-- 
--  ou dimensionada										--
--  ATRIBUTOS: arquivo,comprimento,altura,x,y,*posicao	--
--  *Posicao: (base, centro, topo), zoom (true or false)--
----------------------------------------------------------
local function colocarImagem(atributos,telas)
	if naoVazio(atributos) then
		if(atributos.arquivo) then
			print ("COLOQUEI UMA IMAGEM")
			local imagem = display.newImage(atributos.arquivo,system.ResourceDirectory)-- MODIFICAÇÂO PARA MONTADOR --
			imagem.anchorX,imagem.anchorY = 0,0
			--POSICAO CENTRO
			if(atributos.posicao=='centro') then	
				imagem.anchorX=.5;
				imagem.anchorY=.5;
				imagem.y = H/2
				imagem.x = W/2
			--POSICAO TOPO
			elseif(atributos.posicao=='topo') then
				imagem.anchorX=.5;
				imagem.anchorY=0;
				imagem.x = W/2
				imagem.y = 0
			--POSICAO BASE
			elseif(atributos.posicao=='base') then
				imagem.anchorX=.5;
				imagem.anchorY=1;
				imagem.x = W/2
				imagem.y = H
			else
				imagem.anchorX=0;
				imagem.anchorY=0
				
				
			end 
			if atributos.altura and atributos.comprimento then
				print("tem altura e comprimento")
				imagem.y = display.contentCenterY - (atributos.altura/2)
				imagem.x = display.contentCenterX - (atributos.comprimento/2)
			elseif atributos.altura then
				print("tem altura apenas")
				imagem.y = display.contentCenterY - (atributos.altura/2)
				imagem.x = display.contentCenterX - (imagem.width/2)
			elseif atributos.comprimento then
				print("tem comprimento apenas")
				imagem.x = display.contentCenterX - (atributos.comprimento/2)
				imagem.y = display.contentCenterY - (imagem.height/2)
			else
				--imagem.width,imagem.height = W,H
				local auxiliarW = imagem.width
				local auxiliarH = imagem.height
				local aux2 = W/imagem.width
				imagem.width = aux2*imagem.width
				imagem.height = aux2*imagem.height
				print("portrait")
				end
			if(atributos.url) then
				local function onClickLink(event)
					system.openURL(atributos.url)
				end
				imagem:addEventListener('tap', onClickLink)
			end
			if (atributos.comprimento) then
				imagem.width=atributos.comprimento;
			end
			if (atributos.altura) then
				imagem.height=atributos.altura
			end
			if (atributos.x) then
				imagem.anchorX=0;
				imagem.x=atributos.x
			end
			if (atributos.y) then
				meioY = display.contentCenterY
				imagem.anchorY=0;
				imagem.y= atributos.y;
			end
			if TemUmaImagem[1] == 0 then
				TemUmaImagem[3] = imagem.y
				TemUmaImagem[2] = imagem.x
				TemUmaImagem[5] = imagem.height
				TemUmaImagem[4] = imagem.width
			elseif TemUmaImagem[1] == 1 then
				if TemUmaImagem[3] < display.contentHeight/2 then
				else
					TemUmaImagem[3] = imagem.y
					TemUmaImagem[2] = imagem.x
					TemUmaImagem[5] = imagem.height
					TemUmaImagem[4] = imagem.width
				end
			end
			TemUmaImagem[1] = 1
			imagem.pOsicao = imagem.y + imagem.height
			imagem.posicao1 = atributos.posicao
			if(atributos.posicao=='base') then
				if telas then
						if telas.texto then
							print("\n\nTELAS.TEXTO\n\n")
							local texto = ead.colocarTexto(telas.texto)
							imagem.anchorY = 0
							
							if telas.texto.y then
								imagem.y = texto.y+ texto.height + telas.texto.y
							else
								imagem.y = texto.y+ texto.height + H
							end
							texto:removeSelf()
							texto = nil
						end
						if telas.textos then
							for txt=1,#telas.textos do
								print("\n\nTELAS.TEXTOS"..txt.."\n\n")
								local textos = ead.colocarTexto(telas.textos[txt])
								imagem.anchorY = 0
								imagem.y = textos.y + textos.height
								textos:removeSelf()
								textos = nil
							end
						end
				end
			end
			if atributos.zoom then
				imagem.zoom = atributos.zoom
			else
				imagem.zoom = "sim"
			end
			return imagem;
		end
	end
end
M.colocarImagem = colocarImagem

----------------------------------------------------------
--	COLOCAR Telas IMAGEMs								--
--	Funcao responsavel por colocar uma imagem			--
--  na tela, podendo ser tela inteira					-- 
--  ou dimensionada										--
--  ATRIBUTOS: arquivo,comprimento,altura,x,y,*posicao	--
--  *Posicao: base, centro, topo, zoom (true or false)	--
----------------------------------------------------------
----------------------------------------------------------------------
-- NUMERO DAS PAGINAS ------------------------------------------------
----------------------------------------------------------------------
local numeroPagina = paginaAtual
local function criarNumeroDasPaginas()
	
	local NumeroPaginas = display.newText(paginaAtual,0,0,native.systemFontBold,40)
	NumeroPaginas.anchorX = 1; NumeroPaginas.anchorY = 0
	if system.getInfo( "platform" ) == "win32" then--win32
		NumeroPaginas.rotation = 0
		NumeroPaginas.y = H- NumeroPaginas.width*1.35 - 50
		NumeroPaginas.x = W - 20
	else
		NumeroPaginas.rotation = 90
		NumeroPaginas.y = H- NumeroPaginas.width
		NumeroPaginas.x = W - 20
	end
	
	NumeroPaginas:setFillColor(1,1,0)

	if travarOrientacaoLado == false then
		NumeroPaginas.rotation = 0
		NumeroPaginas.x = W - NumeroPaginas.width - 50
		NumeroPaginas.y = H - NumeroPaginas.height - 50
		local function mudarLocalNumeroPagina()
				if system.orientation == "landscapeRight" then
					if system.getInfo( "platform" ) == "win32" then--win32
						NumeroPaginas.rotation = 0
						NumeroPaginas.x = W - NumeroPaginas.width*1.35 - 50
						NumeroPaginas.y = H - NumeroPaginas.height*1.35 - 50
					else
						if NumeroPaginas.width then
							NumeroPaginas.rotation = 90
							NumeroPaginas.y = H - NumeroPaginas.width
							NumeroPaginas.x = 50 + NumeroPaginas.height 
						end
					end
					print("\n\nRIGHT NUMERO\n\n")
				elseif system.orientation == "landscapeLeft" then
					if NumeroPaginas.width then
						NumeroPaginas.rotation = 270
						NumeroPaginas.y = 50 + NumeroPaginas.width
						NumeroPaginas.x = W-50
					end
					print("\n\nRIGHT NUMERO\n\n")
				elseif system.orientation == "portrait" then
					if NumeroPaginas.width then
						NumeroPaginas.rotation = 0
						NumeroPaginas.x = W - NumeroPaginas.width - 50
						NumeroPaginas.y = H - NumeroPaginas.height - 50
					end
					print("\n\nPORTRAIT NUMERO\n\n")
				end
		end
		Runtime:addEventListener("orientation", mudarLocalNumeroPagina)
	end

	if numeroPaginas == true then
			Runtime:addEventListener("enterFrame",
				function()
					NumeroPaginas.text = paginaAtual;
					NumeroPaginas.isVisible = true;
				end
			)
		end
	return NumeroPaginas
end
----------------------------------------------------------------------
----------------------------------------------------------------------
ComecouNumeroPaginas = false
local NumeroPaginas
local function criarTelasImagens(telas,atributos)
	NumeroPaginas = criarNumeroDasPaginas()
	local grupoTelasImagens = {}
	local grupoTelaAudios = {}
	local grupoTelaVideos = {}
	local grupoTelas = {}
	if ComecouNumeroPaginas == false then
		local telasAnteriores = #telas
		local telasPosteriores = nil
		Runtime:addEventListener("enterFrame",
			function()
			NumeroPaginas.text = paginaAtual - telasAnteriores;
				if paginaAtual - telasAnteriores < 1 then
					NumeroPaginas.isVisible = false;
				else
					NumeroPaginas.isVisible = true;
				end;
				if telasPosteriores ~= nil then
					if paginaAtual > telasPosteriores then
						NumeroPaginas.isVisible = false;
					elseif paginaAtual - telasAnteriores < 1 then
						NumeroPaginas.isVisible = false;
					else
						NumeroPaginas.isVisible = true;
					end;
				end;
			end
		)
		ComecouNumeroPaginas = true
	end
	
	----------------------------------
	-- VERIFICANDO SE EXITEM AUDIOS --
	----------------------------------
	local audio = {}
	--local path = system.pathForFile('main.lua', system.ResourceDirectory):sub(1, -9)
	--local opa = display.newText("resourceDirectory 1 = ".. path,W/2,H/7,720,0)
	--opa:setFillColor(.8,0,0)

	for i = 0,atributos.numero-1 do
		local fileName1 =atributos.pasta .. "/Sons/som (".. i+1 ..").wav"
		local fileName2 =atributos.pasta .. "/Sons/som (".. i+1 ..").mp3"
		local fileName3 =atributos.pasta .. "/Sons/som (".. i+1 ..").WAV"
		local fileName01 ="/som ("..i+1 ..").wav"
		local fileName02 ="/som ("..i+1 ..").mp3"
		local fileName03 ="/som ("..i+1 ..").WAV"

		if media.newEventSound( fileName1 ) then
			audio[i] = fileName01
			media.stopSound()
		elseif media.newEventSound( fileName2 ) then
			audio[i] = fileName02
			media.stopSound()
		elseif media.newEventSound( fileName3 ) then
			audio[i] = fileName03
			media.stopSound()
		else
			audio[i] = nil
		end
	end
	for i =0,atributos.numero-1 do
		print("audioFile = ".. tostring(audio[i]))
	end
	----------------------------------
	-- VERIFICANDO SE EXITEM VIDEOS --
	----------------------------------
	local video = {}
	local videoNumero = {}
	local path = system.pathForFile( atributos.pasta.."/Videos/videos.txt", system.ResourceDirectory )
 
	-- Open the file handle
	if ( path ) then
		local file, errorString = io.open( path, "r" )
	 
		if not file then
			print( "error: " .. errorString )
		else
			-- Output lines
			local aux1 = ""
			local aux2 = ""
			for line in file:lines() do
				print( line )				
				aux1,aux2 = line:match("([^,]+),([^,]+)")
				video[aux1-1] = "/video ("..aux1 ..")."..aux2
			end
			-- Close the file handle
			file:close()
		end
	end
	if not path then
		file = nil
		path = nil
		errorString = nil
		line = nil

		for i = 0,atributos.numero-1 do
			
			local fileName1 =atributos.pasta .. "/Videos/video (".. i+1 ..").mp4"
			local fileName2 =atributos.pasta .. "/Videos/video (".. i+1 ..").m4v"
			local fileName01 ="/video ("..i+1 ..").mp4"
			local fileName02 ="/video ("..i+1 ..").m4v" 
			local filePath = system.pathForFile( fileName1..".txt", system.ResourceDirectory )
			if ( filePath ) then
					local file, errorString = io.open( filePath, "r" )
					
					if not file then
						-- Error occurred; output the cause
						print( "File error: " .. errorString )
						
					else
						-- File exists!
						print( "File found: " .. fileName01 )
						video[i] = fileName01
						-- Close the file handle
						file:close()
					end
			end
						local filePath2 = system.pathForFile( fileName2..".txt", system.ResourceDirectory )
						if ( filePath2 ) then
							local file, errorString = io.open( filePath2, "r" )
							
							if not file then
								-- Error occurred; output the cause
								print( "File error: " .. errorString )
							else
								-- File exists!
								print( "File found: " .. fileName02 )
								video[i] = fileName02
								-- Close the file handle
								file:close()
							end
						end
		end
	end
	--===================================================================
	-- NAO AVANCAR ARQUIVO ==============================================
	local naoAvancar = {}
	local path = system.pathForFile( "naoAvancarAudios.txt", system.ResourceDirectory )
	
	-- Open the file handle
	local file, errorString = io.open( path, "r+" )
	local xx=0
	local ignorar = true
	if not file then
		-- Error occurred; output the cause
		print( "File error: " .. errorString )
	else
		-- Output lines
		for line in file:lines() do
			--print( line )
			if ignorar == true then
			else
				naoAvancar[xx] = line
				xx = xx+1
			end
			ignorar = false
		end
		-- Close the file handle
		io.close( file )
	end
	for i=0,#naoAvancar do
		local aux = tonumber(naoAvancar[i])
		naoAvancar[i] = aux
	end
	 
	file = nil
	-- FIM ==============================================================
	----------------------------------
	----------------------------------
	if atributos.ImagensAnimacao then
		naoTemAnimacao = false
	else
		naoTemAnimacao = true
	end
	local auxAnim = 1
	if naoVazio(atributos) then
		if atributos.numero then
			for i = 0,atributos.numero-1 do
				grupoTelasImagens[i] = {posicao = atributos.posicao,arquivo = atributos.pasta.."/("..i+1 ..")."..atributos.extencao,zoom = atributos.zoom,comprimento = atributos.comprimento,altura = atributos.altura,x = atributos.z,y = atributos.y}
				------ Verificar ANIMAÇÃO ------
				if naoTemAnimacao == false and atributos.ImagensAnimacao[auxAnim] == i+1 then
						local aux1 = nil; local aux2 = nil;
						if atributos.VetorTempoPorAnimacao and atributos.NumeroImagensAnimacao then
							if atributos.VetorTempoPorAnimacao[auxAnim] then
								aux1 = atributos.VetorTempoPorAnimacao[auxAnim]
							end
						end
						if atributos.VetorSomAnimacao then
							if atributos.VetorSomAnimacao[auxAnim] then
								aux2 = atributos.VetorAnimacao[auxAnim] .. "/" .. atributos.VetorSomAnimacao[auxAnim]
							end
						end
						print("PastaIMagens = " .. atributos.VetorAnimacao[auxAnim])
						local animacaoAux = {pastaImagens = atributos.VetorAnimacao[auxAnim], tempoPorImagem = aux1, som = aux2, extensao = atributos.ExtensaoImagensAnimacao, numeroImagens = atributos.NumeroImagensAnimacao}
						grupoTelas[i] = {imagem = grupoTelasImagens[i], animacao = animacaoAux}
						auxAnim = auxAnim+1
				------ Verificar SOM ----------
				elseif audio[i] == ("/som (" .. i+1 .. ").wav") or audio[i] == ("/som (" .. i+1 .. ").mp3") or audio[i] == ("/som (" .. i+1 .. ").WAV") then 
					print("audio criado = "..atributos.pasta..audio[i])
					if naoAvancar and naoAvancar ~= {} then
						local achou = false
						for j =0,#naoAvancar do
							if naoAvancar[j] == i+1 then
								grupoTelaAudios[i] = {arquivo = atributos.pasta.."/Sons"..audio[i],imagemReiniciar = "reiniciar.png",x = W/2,y = 0,avancar = "nao", imagemReiniciarHeight = 40, imagemPauseHeight = 40 }
								achou = true
							elseif achou == false then
								grupoTelaAudios[i] = {arquivo = atributos.pasta.."/Sons"..audio[i],imagemReiniciar = "reiniciar.png",x = W/2,y = 0,avancar = "sim", imagemReiniciarHeight = 40, imagemPauseHeight = 40 }
							end
						end
					else
						grupoTelaAudios[i] = {arquivo = atributos.pasta.."/Sons"..audio[i],imagemReiniciar = "reiniciar.png",x = W/2,y = 0,avancar = "sim"}
					end
					-- Verificar AUDIO com VIDEO --
					if video[i] == ("/video (" .. i+1 .. ").mp4") or video[i] == ("/video (" .. i+1 .. ").m4v") then 
						if naoAvancar and naoAvancar ~= {} then
							local achou = false
							for j =0,#naoAvancar do
								if naoAvancar[j] == i+1 then
									grupoTelaVideos[i] = {arquivo = atributos.pasta.."/Videos"..video[i],avancar = "nao"}
									achou = true
								elseif achou == false then
									grupoTelaVideos[i] = {arquivo = atributos.pasta.."/Videos"..video[i],avancar = "sim"}
								end
							end
						else
							grupoTelaVideos[i] = {arquivo = atributos.pasta.."/Videos"..audio[i],avancar = "sim"}
						end 
						print("\n\n\n\ncriou video = "..i.."\n\n\n\n")
						grupoTelas[i] = {imagem = grupoTelasImagens[i], som = grupoTelaAudios[i], video = grupoTelaVideos[i]}
					else
						grupoTelas[i] = {imagem = grupoTelasImagens[i], som = grupoTelaAudios[i]}
					end
				------ Verificar VIDEO ----------
				elseif video[i] == ("/video (" .. i+1 .. ").mp4") or video[i] == ("/video (" .. i+1 .. ").m4v") then 
					if naoAvancar and naoAvancar ~= {} then
						local achou = false
						for j =0,#naoAvancar do
							if naoAvancar[j] == i+1 then
								grupoTelaVideos[i] = {arquivo = atributos.pasta.."/Videos"..video[i],avancar = "nao"}
								achou = true
							elseif achou == false then
								grupoTelaVideos[i] = {arquivo = atributos.pasta.."/Videos"..video[i],avancar = "sim"}
							end
						end
					else
						grupoTelaVideos[i] = {arquivo = atributos.pasta.."/Videos"..audio[i],avancar = "sim"}
					end 
					print("\n\n\n\ncriou video = "..i.."\n\n\n\n")
					grupoTelas[i] = {imagem = grupoTelasImagens[i], video = grupoTelaVideos[i]}
				else
					grupoTelas[i] = {imagem = grupoTelasImagens[i]}
				end
				telas[#telas+1] = grupoTelas[i]
			end
		end
	end
	telasPosteriores = #telas
	return telas--grupoTelas
end
M.criarTelasImagens = criarTelasImagens
--------------------------------------------------
--	COLOCAR SOM									--
--	Funcao responsavel por tocar som, 			--
--  aceita arquivos wav e mp3					--
--  ATRIBUTOS: arquivo ,temImagem, imagemReiniciar,	largura, altura					--
-- imagemPause, imagemPauseHeight, imagemPauseWidth
--------------------------------------------------
local function colocarSom(atributos,telas)
	audio.stop()
	--for i = 1,audio.totalChannels do
	--	audio.dispose( 1 )
	--end
	print("\n".. atributos.arquivo .."\n")
	print("parou o som anterior")
	if naoVazio(atributos) then
		if(atributos.arquivo) then
			local som = audio.loadStream(atributos.arquivo)
			print("rodou o som")
			local function onComplete(event)
				if atributos.avancar == "sim" then
					if event.completed then
						criarCursoAux(telas, paginaAtual+1)
						paginaAtual=paginaAtual+1
					end
				end
			end
			
			local som2 = audio.play( som,{ onComplete=onComplete })
			local imagemSom = nil
			local imagemPause = nil
			if atributos.imagemReiniciar then
				imagemSom = display.newImage(atributos.imagemReiniciar,W/2,0)
				imagemSom.anchorX = 0; imagemSom.anchorY = 0
				if atributos.imagemReiniciarHeight then
					imagemSom.height = atributos.imagemReiniciarHeight
				end
				if atributos.imagemReiniciarWidth then
					imagemSom.width = atributos.imagemReiniciarWidth
				end
				if atributos.imagemPause then
					imagemPause = display.newImage(atributos.imagemPause,W/2,H/2 + imagemSom.height + 20)
					imagemPause.anchorX = 0.5; imagemPause.anchorY = 0
					imagemPause.x = imagemSom.x + imagemSom.width/2
					imagemPause.y = 0
					if atributos.imagemPauseHeight then
						imagemPause.height = atributos.imagemPauseHeight
					end
					if atributos.imagemPauseWidth then
						imagemPause.width = atributos.imagemPauseWidth
					end
				else
					imagemPause = display.newImage("pause.png",W/2,H/2 + imagemSom.height + 20)
					imagemPause.height, imagemPause.width = imagemSom.width,imagemSom.width
					imagemPause.anchorX = 0.5; imagemPause.anchorY = 0
					imagemPause.x = imagemSom.x + imagemSom.width/2 + 10 + imagemPause.width/2
					imagemPause.y = 0
					if atributos.imagemPauseHeight then
						imagemPause.height = atributos.imagemPauseHeight
					end
					if atributos.imagemPauseWidth then
						imagemPause.width = atributos.imagemPauseWidth
					end
				end
				if atributos.x then
					imagemSom.x = atributos.x - imagemSom.width/2
				end
				if atributos.y then
					imagemSom.y = atributos.y
				end
			else
				if atributos.temImagem == "nao" then
				else
					local Mp3 = string.find( atributos.arquivo, ".mp3" )
					local Wav = string.find( atributos.arquivo, ".wav" )
					local Wma = string.find( atributos.arquivo, ".wma" )
					if Mp3 ~= nil then
						imagemSom = display.newImage("audioMp3.png",W/2,H/2)
						imagemPause = display.newImage("pause.png",W/2,H/2 + imagemSom.height + 20)
					elseif Wav ~= nil then
						imagemSom = display.newImage("audioWav.png",W/2,H/2)
						imagemPause = display.newImage("pause.png",W/2,H/2 + imagemSom.height + 20)
					elseif Wma ~= nil then
						imagemSom = display.newImage("audioWma.png",W/2,H/2)
						imagemPause = display.newImage("pause.png",W/2,H/2 + imagemSom.height + 20)
					else
						imagemSom = display.newImage("audioBlank.png",W/2,H/2)
						imagemPause = display.newImage("pause.png",W/2,H/2 + imagemSom.height + 20)
					end	
					imagemPause.height, imagemPause.width = imagemSom.width/1.5,imagemSom.width/1.5
				end
			end
			if atributos.largura then
				imagemSom.width = atributos.largura
			end
			if atributos.altura then
				imagemSom.height = atributos.altura
			end
			--imagemPause.width = imagemSom.width/2
			--imagemPause.height = imagemSom.width/2
			local function RodarNovamenteSom()
				audio.stop(som2)
				audio.seek(0,som)
				audio.play(som)
			end	
			imagemSom:addEventListener("tap",RodarNovamenteSom)	
			local function RodarNovamenteSom()
				audio.pause(som2)
			end	
			imagemPause:addEventListener("tap",RodarNovamenteSom)
			if system.getInfo( "platform" ) == "win32" then--win32
				imagemSom.xScale = 1.5
				imagemSom.yScale = 1.5
				imagemPause.xScale = 1.5
				imagemPause.yScale = 1.5
				imagemPause.x = imagemSom.x + imagemSom.width*1.5 + imagemPause.width*1.5/2 + 10
			end
			local retorno = {imagemSom, imagemPause, som2}
			return retorno
		end
	end
	
end
M.colocarSom = colocarSom
------------------------------------------------------------------
--	COLOCAR HTML View											--
--	Funcao responsavel por abrir arquivo de html e mostra-lo, 	--
--  aceita arquivos htm, html									--
--  ATRIBUTOS: arquivo, x, y, largura, altura										--
------------------------------------------------------------------
local function colocarHTML(atributos)
	if naoVazio(atributos) then
		if(atributos.arquivo) then
			local posx = display.contentCenterX
			local posy = display.contentCenterY+45
			local larg = display.contentWidth-100
			local alt = display.contentHeight-250
			if atributos.x then
				posx = atributos.x
			end
			if atributos.y then
				posy = atributos.y
			end
			if atributos.largura then
				larg = atributos.largura
				if atributos.largura > W-100 then
					atributos.largura = W-100
				end
			end
			if atributos.altura then
				alt = atributos.altura
				if atributos.altura > H-20 then
					atributos.altura = H-20
				end
			end
			local webView = native.newWebView( posx, posy, larg, alt )
			webView:request( atributos.arquivo, system.ResourceDirectory )
			if (webView.y+webView.height/2) > H then
				webView.y = H/2+45
			end
			if (webView.x+webView.width/2) > W then
				webView.y = W/2
			end
			return webView
		end
	end	
end
M.colocarHTML = colocarHTML
----------------------------------------------------------------------
--	COLOCAR BOTAO 													--
--	Funcao responsavel por criar um botao 							--
--  de acordo com as opcoes desejadas e acoes pre-definidas			--
--  ATRIBUTOS: fundo,titulo,altura,comprimento,x,y,*posicao,*acao 	--
--  *Posicao: base, centro, topo 	  								--
--  *Acoes: iniciaCurso, iniciaPagina  								--
----------------------------------------------------------------------
local function colocarBotao(atributos,telas)
	-- DEFINE ATRIBUTOS DEFAULT
	if atributos == nil then
		atributos = {}
		atributos.titulo = {}
	end 
	if atributos.fundoUp == nil then 
		atributos.fundoUp = "fundo-azul.png"
	end
	if atributos.fundoDown == nil then 
		if atributos.fundoUp == nil then
			atributos.fundoDown = "fundo-azul.png"
		end
	end
	-- ACAO DO BOTAO
	local nnnn
	local xxxx
	local function handleButtonEvent( event )
		if ( "began" == event.phase ) then
			EscalaXBotao = event.target.xScale
			EscalaYBotao = event.target.yScale
			if atributos.fundoDown then
			else
				event.target.xScale = EscalaXBotao - EscalaXBotao/20
				event.target.yScale = EscalaYBotao - EscalaYBotao/20
			end
			nnnn = 0
			xxxx = 0
		elseif("moved" == event.phase or "cancelled" == event.phase) then
			event.target.xScale = EscalaXBotao
			event.target.yScale = EscalaYBotao
			if nnnn then
				if nnnn == 0 then
					xxxx = 1
				end
			end
			nnnn = 1
		elseif ( "ended" == event.phase ) then
			
			if atributos.fundoDown then
					if(atributos.acao and nnnn == 0 and xxxx == 0) then
					print( "Botao pressionado: "..atributos.acao )
					verificaAcaoBotao(atributos.acao,telas)
				end
				if(atributos.acao and nnnn == 1 and xxxx == 1) then
					print( "Botao pressionado: "..atributos.acao )
					verificaAcaoBotao(atributos.acao,telas)
				end
			else
				if(atributos.acao and nnnn == 0 and xxxx == 0 and event.target.xScale < EscalaXBotao) then
					print( "Botao pressionado: "..atributos.acao )
					verificaAcaoBotao(atributos.acao,telas)
				end
				if(atributos.acao and nnnn == 1 and xxxx == 1 and event.target.xScale < EscalaXBotao) then
					print( "Botao pressionado: "..atributos.acao )
					verificaAcaoBotao(atributos.acao,telas)
				end
			end
			if event.target then
				event.target.xScale = EscalaXBotao
				event.target.yScale = EscalaYBotao
			end
			nnnn = 1
	    end
		timer.performWithDelay(1000,
		function() 
			if event.target then 
				if nnnn==0 then 
					event.target.xScale = EscalaXBotao;event.target.yScale = EscalaYBotao; 
				end 
			end 
		end
		,1)
	end
	if atributos.titulo then
		if atributos.titulo.tamanho then
			TamanhoDaFonte = atributos.titulo.tamanho
		else
			TamanhoDaFonte = 40
		end
	end
	if display.contentWidth > display.contentHeight then
		TamaNhoBotao = display.contentWidth
	else
		TamaNhoBotao = display.contentHeight
	end
	local botao = widget.newButton(
    {
        width = TamaNhoBotao/3,
        height = TamaNhoBotao/9,
        defaultFile = atributos.fundoUp,
		overFile = atributos.fundoDown,
        label = "",
		fontSize = TamanhoDaFonte,
        onEvent = handleButtonEvent
		
    })
    --PARAMETRO TITULO
	if atributos.titulo then
		botao:setLabel( atributos.titulo.texto )
	end
	--PARAMETRO FUNDO
	botao.setDefaultFile =atributos.fundoUp
	botao.setOverFile =atributos.fundoDown
	--PARAMETRO ALTURA
	botao.height =atributos.altura;
	--PARAMETRO COMPRIMENTO
	botao.width =atributos.comprimento;
	--POSICAO X, Y
	if(atributos.x) then
		botao.x = atributos.x;
	end
	if(atributos.y) then
		botao.y = atributos.y;
	end
	--POSICAO CENTRO
	if(atributos.posicao=='centro') then
		botao.x = display.contentCenterX
		botao.y = display.contentCenterY
	end
	--POSICAO TOPO
	if(atributos.posicao=='topo') then
		botao.x = W - (W/2)
	end
	--POSICAO BASE
	if(atributos.posicao=='base') then
		botao.x = W - (W/2)
		botao.y = H - (botao.height/2)
	end   
	if atributos.titulo then
		botao.fontSize = 40
	end
	return botao
end
M.colocarBotao = colocarBotao
----------------------------------------------------------------------
--	COLOCAR TEXTO 													--
--	Funcao responsavel por criar um texto 							--
--  de acordo com as opcoes desejadas e acoes pre-definidas			--
--  ATRIBUTOS: texto, url, tamanho, eNegrito,*posicao,*fonte     	--
--  *Posicao: topo, centro, base	  								--
--  *Fonte: arial, times, calibri   								--
--  alinhamento: esquerda, direita, meio, justificado				--

----------------------------------------------------------------------
local justify = require("justify")
local function colocarTexto(atributos,imagem)
	local function mudarTamanhoGrupo(texto,grupoTamanho)
		local aux = texto.y + texto.height + 40
		if aux > grupoTamanho then
			grupoTamanho = aux
		end
		
		return grupoTamanho
	end
	local function lerArquivo(fileName)
		local path = system.pathForFile( fileName, system.ResourceDirectory )
		local contents
		-- Open the file handle
		local file, errorString = io.open( path, "r" )
		 
		if not file then
			-- Error occurred; output the cause
			print( "File error: " .. errorString )
		else
			-- Read data from file
			contents = file:read( "*a" )
			-- Output the file contents
			print( "Contents of " .. path .. "\n" .. contents )
			-- Close the file handle
			io.close( file )
		end
		return contents
	end
	if atributos.arquivo then
		atributos.texto = lerArquivo(atributos.arquivo)
	end
	if naoVazio(atributos) then
		grupoTexto = display.newGroup()
		grupoTexto.tamanho = 0
		local options = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = H/2,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 20,
		    align = "center"
		}
			
		local options2 = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = H/2,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 20,
		    align = "center"
		}
		--POSICAO CENTRO
		if(atributos.posicao=='centro') then
			options.x = display.contentCenterX
			options.y = display.contentCenterY
		--POSICAO TOPO
		elseif(atributos.posicao=='topo') then
			options.x = W - (W/2)
			options.y = 50
		--POSICAO BASE
		elseif(atributos.posicao=='base') then
			options.x = W - (W/2)
			options.y = 2*H/3
		end
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamento=='esquerda') then
			options.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamento=='direita') then
			options.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamento=='meio') then
			options.align = "center"
		end
		if(atributos.alinhamentoSub=='esquerda') then
			options2.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamentoSub=='direita') then
			options2.align = "right"
			options2.width = W/2 + W/10
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamentoSub=='meio') then
			options2.align = "center"
		end
		--FONTES
		if(atributos.fonte =='arial') then
			options.font = 'Arial'
		elseif(atributos.fonte=='times') then
			options.font = 'Times'
		elseif(atributos.fonte=='calibri') then
			options.font = native.systemFont
		elseif(atributos.fonte=='Brush Script Std') then
			options.font = 'Brush Script Std'
		elseif(atributos.fonte=='Segoe Script') then
			options.font = 'Segoe Script'
		elseif(atributos.fonte=='French Script MT') then
			options.font = 'French Script MT'
		elseif(atributos.fonte=='Freestyle Script') then
			options.font = 'Freestyle Script'
		elseif(atributos.fonte=='Kunstler Script') then
			options.font = 'Kunstler Script'
		elseif(atributos.fonte=='Matura MT Script Capitals') then
			options.font = 'Matura MT Script Capitals'
		elseif(atributos.fonte=='Vladimir Script') then
			options.font = 'Vladimir Script'
		elseif(atributos.fonte=='Brush Script Std') then
			options.font = 'Brush Script Std'
		end
		if(atributos.x) then
			options.x = atributos.x
		end
		if(atributos.y) then
			options.y = atributos.y
		end
		if(atributos.texto) then
			options.text = atributos.texto;
		end
		if(atributos.subtitulo) then
			options2.text = atributos.subtitulo;
		end
		if(atributos.tamanho) then
			options.fontSize = atributos.tamanho;
		end
		if(atributos.subtituloTamanho) then
			options2.fontSize = atributos.subtituloTamanho;
		end
		if(atributos.eNegrito and atributos.eNegrito=='sim') then
			options.font = native.systemFontBold;
		end
		if(atributos.subtituloeNegrito) then
			options2.font = native.systemFontBold;
		end
		local fillColorx = { 0, 0.2, 0.13 }
		if PlanoDeFundoLibEA == "preto" then
			fillColorx = {1,1,1};

		end
		if(atributos.cor) then
			r = atributos.cor[1]/255; g = atributos.cor[2]/255; b = atributos.cor[3]/255
			fillColorx = {r,g,b};
		end
		local texto
		if(atributos.alinhamento=='justificado') then
			texto = justify.justifyFull {
				maxWidth  = 650,
				rtl       = false,
				text      = options.text, 
				font      = options.font, 
				fontSize  = options.fontSize,
				fillColor = fillColorx
			}
			texto.anchorY = 0
			texto.x = 30
			texto.y = options.y
		else
			texto = display.newText( options ) 
			texto.anchorY = 0
			texto:setFillColor(fillColorx[1],fillColorx[2],fillColorx[3])
		end
		if atributos.y or atributos.posicao == "topo" or atributos.posicao == "base" then
		else
			texto.y = H/2-texto.height/2
		end
		------------------------------------------------------
		-- VERIFICAR SE TEM IMAGEM EMBAIXO E COLOCAR ABAIXO --
		------------------------------------------------------
		if atributos.atraves == false then
			if imagem then
				if imagem[1] then
				
				else
					if imagem.posicao1 == "base" then
					else
						if imagem.pOsicao < H/2 then
							if imagem.pOsicao > (texto.y-texto.height/2) then
								if(atributos.alinhamento=='justificado') then
									texto.y = imagem.pOsicao --+ texto.height/2
								else
									texto.y = imagem.pOsicao + texto.height/2
								end
							end
						end
					end
				end
			end
		end
		------------------------------------------------------
		------------------------------------------------------
		grupoTexto.tamanho = mudarTamanhoGrupo(texto,grupoTexto.tamanho)
		if(atributos.y) then
			texto.anchorY = 0
		end
		--texto:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
		grupoTexto:insert(texto)
		if atributos.subtitulo then
			texxto2 = display.newText( options2 )
			texxto2.anchorY = 0
			texxto2:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
			texxto2.y = texto.y+texto.height+20
			grupoTexto:insert(texxto2)
			if(atributos.alinhamento=='justificado') then
				texxto2.y = texto.y+texto.height+texxto2.height/2
			end
			grupoTexto.tamanho = mudarTamanhoGrupo(texxto2,grupoTexto.tamanho)
			if options2.align == "right" then
				local textinho = texxto2.text
				texxto2.text = textinho .. " "
			end
			if(atributos.alinhamentoSub=='direita') then
				texxto2.anchorX = 1
				texxto2.x = W
			end
		end
		if PlanoDeFundoLibEA == "preto" then
			if atributos.subtitulo then
				texxto2:setFillColor(1,1,1);
			end
		end
		
		if(atributos.cor) then
			if atributos.subtitulo then
				r = atributos.cor[1]/255; g = atributos.cor[2]/255; b = atributos.cor[3]/255
				texxto2:setFillColor(r,g,b);
			end
		end
		if(atributos.url) then
			local function onClickLink(event)
	    		system.openURL(atributos.url)
	    	end
	    	texto:addEventListener('tap', onClickLink)
		end
		if(atributos.subtituloUrl) then
			local function onClickLink(event)
	    		system.openURL(atributos.subtituloUrl)
	    	end
	    	texxto2:addEventListener('tap', onClickLink)
		end
		local function fecharSite()
			webView:removeSelf()
			botaoFechar:removeSelf()
			return true
		end
		if(atributos.urlEmbeded) then
			local function onClickEnter(event)
				webView = native.newWebView( display.contentCenterX, display.contentCenterY, 700, 900 )
				webView:request( atributos.urlEmbeded )
				grupoTexto.tamanho = mudarTamanhoGrupo(webView,grupoTexto.tamanho)
				grupoTexto:insert(webView)
				botaoFechar = display.newRoundedRect(W/2 + 270,H/2 + 720,50,50,5)
				botaoFechar:setFillColor(.7,.7,.7);botaoFechar.strokeWidth = 5; botaoFechar:setStrokeColor(0.4,0.4,0.4)
				botaoFechar.texto = display.newText("X",botaoFechar.x,botaoFechar.y,native.systemFont,40)
				botaoFechar:addEventListener("tap",fecharSite)
				grupoTexto:insert(botaoFechar)
				grupoTexto:insert(botaoFechar.texto)
				grupoTexto.tamanho = mudarTamanhoGrupo(botaoFechar,grupoTexto.tamanho)
			end
			texto:addEventListener('tap', onClickEnter)
		end
		if(atributos.subtituloUrlEmbeded) then
			local function onClickEnter(event)
				webView = native.newWebView( display.contentCenterX, display.contentCenterY, 700, 900 )
				webView:request( atributos.subtituloUrlEmbeded )
				grupoTexto:insert(webView)
				grupoTexto.tamanho = mudarTamanhoGrupo(webView,grupoTexto.tamanho)
				botaoFechar = display.newRoundedRect(W/2 + 270,H/2 + 720,50,50,5)
				botaoFechar:setFillColor(.7,.7,.7);botaoFechar.strokeWidth = 5; botaoFechar:setStrokeColor(0.4,0.4,0.4)
				botaoFechar.texto = display.newText("X",botaoFechar.x,botaoFechar.y,native.systemFont,40)
				botaoFechar:addEventListener("tap",fecharSite)
				grupoTexto:insert(botaoFechar)
				grupoTexto:insert(botaoFechar.texto)
				grupoTexto.tamanho = mudarTamanhoGrupo(botaoFechar,grupoTexto.tamanho)
			end
			texxto2:addEventListener('tap', onClickEnter)
		end
		grupoTexto.texto = texto
		if texxto2 then
			grupoTexto.texxto2 = texxto2
		end
		return grupoTexto
	end
end
M.colocarTexto = colocarTexto
----------------------------------------------------------------------
--	COLOCAR TITULO 													--
--	Funcao responsavel por criar um texto 							--
--  de acordo com as opcoes desejadas e acoes pre-definidas			--
--  ATRIBUTOS: texto, url, tamanho, eNegrito,*posicao,*fonte     	--
--  *Posicao: topo, centro, base	  								--
--  *Fonte: arial, times, calibri   								--
--  alinhamento: esquerda, direita, meio, justificado				--
----------------------------------------------------------------------
local justify = require("justify")
local function colocarTitulo(atributos,imagem)
	local function mudarTamanhoGrupo(texto,grupoTamanho)
		local aux = texto.y + texto.height + 40
		if aux > grupoTamanho then
			grupoTamanho = aux
		end
		
		return grupoTamanho
	end
	local function lerArquivo(fileName)
		local path = system.pathForFile( fileName, system.ResourceDirectory )
		local contents
		-- Open the file handle
		local file, errorString = io.open( path, "r" )
		 
		if not file then
			-- Error occurred; output the cause
			print( "File error: " .. errorString )
		else
			-- Read data from file
			contents = file:read( "*a" )
			-- Output the file contents
			print( "Contents of " .. path .. "\n" .. contents )
			-- Close the file handle
			io.close( file )
		end
		return contents
	end
	if atributos.arquivo then
		atributos.texto = lerArquivo(atributos.arquivo)
	end
	if naoVazio(atributos) then
		grupoTexto = display.newGroup()
		grupoTexto.tamanho = 0
		local options = 
		{
			anchorY = 0,
		    text = "",
		    x = (W/2)+20,
		    y = H/2,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 20,
		    align = "center"
		}
			
		local options2 = 
		{
		    text = "",
		    x = (W/2)+20,
		    y = H/2,
		    width = W-20,
		    height = 0,
		    font = native.systemFont,
		    fontSize = 20,
		    align = "center"
		}
		--POSICAO CENTRO
		if(atributos.posicao=='centro') then
			options.x = display.contentCenterX
			options.y = display.contentCenterY
		--POSICAO TOPO
		elseif(atributos.posicao=='topo') then
			options.x = W - (W/2)
			options.y = display.contentCenterY - H/3.5	
		--POSICAO BASE
		elseif(atributos.posicao=='base') then
			options.x = W - (W/2)
			options.y = H - display.contentCenterY/3
		end
		--ALINHAMENTO ESQUERDA
		if(atributos.alinhamento=='esquerda') then
			options.align = "left"
		--ALINHAMENTO DIREITA
		elseif(atributos.alinhamento=='direita') then
			options.align = "right"
		--ALINHAMENTO MEIO
		elseif(atributos.alinhamento=='meio') then
			options.align = "center"
		end
		--FONTES
		if(atributos.fonte =='arial') then
			options.font = 'Arial'
		elseif(atributos.fonte=='times') then
			options.font = 'Times'
		elseif(atributos.fonte=='calibri') then
			options.font = native.systemFont
		end
		if(atributos.x) then
			options.x = atributos.x
		end
		if(atributos.y) then
			options.y = atributos.y
		end
		if(atributos.texto) then
			options.text = atributos.texto;
		end
		if(atributos.subtitulo) then
			options2.text = atributos.subtitulo;
		end
		if(atributos.tamanho) then
			options.fontSize = atributos.tamanho;
		end
		if(atributos.subtituloTamanho) then
			options2.fontSize = atributos.subtituloTamanho;
		end
		if(atributos.eNegrito and atributos.eNegrito=='sim') then
			options.font = native.systemFontBold;
		end
		if(atributos.subtituloeNegrito) then
			options2.font = native.systemFontBold;
		end
		if atributos.subtituloAlign then
			options2.align = atributos.subtituloAlign
		end
		local fillColorx = { 0, 0.2, 0.13 }
		if PlanoDeFundoLibEA == "preto" then
			fillColorx = {1,1,1};
			if atributos.subtitulo then
			end
		end
		if(atributos.cor) then
			r = atributos.cor[1]/255; g = atributos.cor[2]/255; b = atributos.cor[3]/255
			fillColorx = {r,g,b};
		end
		local texto
		if(atributos.alinhamento=='justificado') then
			texto = justify.justifyFull {
				maxWidth  = 650,
				rtl       = false,
				text      = options.text, 
				font      = options.font, 
				fontSize  = options.fontSize,
				fillColor = fillColorx
			}
			texto.x = 30
			texto.y = options.y
		else
			texto = display.newText( options ) 
			texto:setFillColor(fillColorx[1],fillColorx[2],fillColorx[3])
		end
		------------------------------------------------------
		-- VERIFICAR SE TEM IMAGEM EMBAIXO E COLOCAR ABAIXO --
		------------------------------------------------------

		if imagem then
			if imagem[1] then
			
			else
				if imagem.posicao1 == "base" then
				else
					if imagem.pOsicao < H/2 then
						if imagem.pOsicao > (texto.y-texto.height/2) then
							if(atributos.alinhamento=='justificado') then
								texto.y = imagem.pOsicao --+ texto.height/2
							else
								texto.y = imagem.pOsicao + texto.height/2
							end
						end
					end
				end
			end
		end
		------------------------------------------------------
		------------------------------------------------------
		grupoTexto.tamanho = mudarTamanhoGrupo(texto,grupoTexto.tamanho)
		if(atributos.y) then
			texto.anchorY = 0
		end
		--texto:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
		grupoTexto:insert(texto)
		if atributos.subtitulo then
			texxto2 = display.newText( options2 )
			
			grupoTexto:insert(texxto2)
			texxto2:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
			texxto2.y = texto.y+texto.height/2+texxto2.height/2
			if(atributos.alinhamento=='justificado') then
				texxto2.y = texto.y+texto.height+texxto2.height/2
			end
			grupoTexto.tamanho = mudarTamanhoGrupo(texxto2,grupoTexto.tamanho)
			if options2.align == "right" then
				local textinho = texxto2.text
				texxto2.text = textinho .. " "
			end
		end
		if PlanoDeFundoLibEA == "preto" then
			if atributos.subtitulo then
				texxto2:setFillColor(1,1,1);
			end
		end
		if(atributos.cor) then
			if atributos.subtitulo then
				r = atributos.cor[1]/255; g = atributos.cor[2]/255; b = atributos.cor[3]/255
				texxto2:setFillColor(r,g,b);
			end
		end
		if(atributos.url) then
			local function onClickLink(event)
	    		system.openURL(atributos.url)
	    	end
	    	texto:addEventListener('tap', onClickLink)
		end
		if(atributos.subtituloUrl) then
			local function onClickLink(event)
	    		system.openURL(atributos.subtituloUrl)
	    	end
	    	texxto2:addEventListener('tap', onClickLink)
		end
		local function fecharSite()
			webView:removeSelf()
			botaoFechar:removeSelf()
			return true
		end
		if(atributos.urlEmbeded) then
			local function onClickEnter(event)
				webView = native.newWebView( display.contentCenterX, display.contentCenterY, 700, 900 )
				webView:request( atributos.urlEmbeded )
				grupoTexto.tamanho = mudarTamanhoGrupo(webView,grupoTexto.tamanho)
				grupoTexto:insert(webView)
				botaoFechar = display.newRoundedRect(W/2 + 270,H/2 + 720,50,50,5)
				botaoFechar:setFillColor(.7,.7,.7);botaoFechar.strokeWidth = 5; botaoFechar:setStrokeColor(0.4,0.4,0.4)
				botaoFechar.texto = display.newText("X",botaoFechar.x,botaoFechar.y,native.systemFont,40)
				botaoFechar:addEventListener("tap",fecharSite)
				grupoTexto:insert(botaoFechar)
				grupoTexto:insert(botaoFechar.texto)
				grupoTexto.tamanho = mudarTamanhoGrupo(botaoFechar,grupoTexto.tamanho)
			end
			texto:addEventListener('tap', onClickEnter)
		end
		if(atributos.subtituloUrlEmbeded) then
			local function onClickEnter(event)
				webView = native.newWebView( display.contentCenterX, display.contentCenterY, 700, 900 )
				webView:request( atributos.subtituloUrlEmbeded )
				grupoTexto:insert(webView)
				grupoTexto.tamanho = mudarTamanhoGrupo(webView,grupoTexto.tamanho)
				botaoFechar = display.newRoundedRect(W/2 + 270,H/2 + 720,50,50,5)
				botaoFechar:setFillColor(.7,.7,.7);botaoFechar.strokeWidth = 5; botaoFechar:setStrokeColor(0.4,0.4,0.4)
				botaoFechar.texto = display.newText("X",botaoFechar.x,botaoFechar.y,native.systemFont,40)
				botaoFechar:addEventListener("tap",fecharSite)
				grupoTexto:insert(botaoFechar)
				grupoTexto:insert(botaoFechar.texto)
				grupoTexto.tamanho = mudarTamanhoGrupo(botaoFechar,grupoTexto.tamanho)
			end
			texxto2:addEventListener('tap', onClickEnter)
		end
		grupoTexto.texto = texto
		if texxto2 then
			grupoTexto.texxto2 = texxto2
		end
		return grupoTexto
	end
end
M.colocarTitulo = colocarTitulo
----------------------------------------------------------------------
--	COLOCAR QUESTAO 												--
--	Funcao responsavel por criar questoes 							--
--  de acordo com as opcoes desejadas e acoes pre-definidas			--
--  ATRIBUTOS: enunciado, respostasCorretas, respostasIncorretas,   --
--  justificativas, *tipo.			    							--
--  *Tipo: V/F, umaEscolha	  									    --
----------------------------------------------------------------------
local function colocarQuestao(atributos)
	respostasfalsasAtivadas	= false	
	local enunciado;
	local textoVerificaQuestoes;
	--Posicao inciais dq questao
		if TemUmaImagem[1] == 1 then
			if TemUmaImagem[3] >= display.contentHeight/2 then
				inicioX = 0;
				inicioY = 0;
				print(inicioX,inicioY)
			elseif TemUmaImagem[3] < display.contentHeight/2 then
				inicioX = 0;
				inicioY = TemUmaImagem[3] + TemUmaImagem[5];
				print(inicioX,inicioY)
			end
			print ("TEM UMA IMAGEM")
		end
		if TemUmaImagem[1] == 0 then
			inicioX = 0;
			inicioY = 0;
			print(inicioX,inicioY)
			print ("NÃO TEM UMA IMAGEM")
		end
	--local inicioX = 0;
	--local inicioY = 0;
	local respostasFalsas = {};
	if naoVazio(atributos) then
		if(atributos.enunciado) then
			enunciado = display.newText(atributos.enunciado, inicioX, inicioY, (W), 0, native.systemFontBold,32)
			if atributos.fonteEnunciado then
				enunciado.size = atributos.fonteEnunciado
			end
			enunciado:setFillColor( 0, 0.2, 0.13 )
			if PlanoDeFundoLibEA == "preto" then
				enunciado:setFillColor(1,1,1);
			end
			if(atributos.corEnunciado) then
				r = atributos.corEnunciado[1]/255; g = atributos.corEnunciado[2]/255; b = atributos.corEnunciado[3]/255
				enunciado:setFillColor(r,g,b);
			end
			enunciado.anchorX = 0 ;	enunciado.x=20;	enunciado.y = inicioY + enunciado.height/2
			inicioX = enunciado.x; inicioY = enunciado.y
		end
		local questoes = {};
		local respostas = {};
		local textoRespostas = {};
		--Validar tipo e juntar respostas de questoes
		if(atributos.tipo) then
			if (atributos.respostasCorretas) then
				respostas = juntarListas(respostas,atributos.respostasCorretas)
			end
			if (atributos.respostasIncorretas) then
				respostasFalsas = atributos.respostasIncorretas
				respostas = juntarListas(respostas, atributos.respostasIncorretas)
			end
					local textoResp = display.newText(1 ..'.( ) '..respostas[1], inicioX+20, inicioY+ enunciado.height, W-50, 0, native.systemFont,28)
					textoResp.anchorY = 0
					textoResp.y = inicioY+ enunciado.height
					if atributos.fonteRespostas then
						textoResp.size = atributos.fonteRespostas
					end
					local variavelnr1 = {textoResp.height,textoResp.y}
					print ("textResp".. 1 .. " = " .. variavelnr1[1])
					textoResp:setFillColor( 0, 0.2, 0.13 )
					if PlanoDeFundoLibEA == "preto" then
						textoResp:setFillColor(1,1,1);
					end
					if(atributos.corRespostas) then
						r = atributos.corRespostas[1]/255; g = atributos.corRespostas[2]/255; b = atributos.corRespostas[3]/255
						textoResp:setFillColor(r,g,b);
					end	
					textoResp.anchorX = 0 
					questoes[1] = textoResp
					
			for i=2,#respostas do
				local textoResp = display.newText(i..'.( ) '..respostas[i], inicioX+20, variavelnr1[1]+variavelnr1[2], W-50, 0, native.systemFont,28)
				textoResp.anchorY = 0
				textoResp.y = variavelnr1[1]+variavelnr1[2] + 5
				if atributos.fonteRespostas then
					textoResp.size = atributos.fonteRespostas
				end
				variavelnr1 = {textoResp.height,textoResp.y}
				textoResp:setFillColor( 0, 0.2, 0.13 )
				if PlanoDeFundoLibEA == "preto" then
					textoResp:setFillColor(1,1,1);
				end
				if(atributos.corRespostas) then
					r = atributos.corRespostas[1]/255; g = atributos.corRespostas[2]/255; b = atributos.corRespostas[3]/255
					textoResp:setFillColor(r,g,b);
				end	
				textoResp.anchorX = 0 
				questoes[i] = textoResp
				
			end
		
			local justificativas = {"N/D"};
			--local textoRespostas = "";
			if (atributos.justificativas and #atributos.justificativas == #respostasFalsas) then
				justificativas = atributos.justificativas
			end

			-- Verificar resposta(s) incorreta(s)
			local function vefificarQuestoes(event)
			    if "ended" == event.phase  then
					if textoRespostas[1] == nil then
						if (atributos.tipo =='V/F') then
							for i=1,#respostasFalsas do
								j = #respostasFalsas - (i-1)
								print("\nJ = " .. j .. "\n")
								local textoEnunciadoRespFalsas= (#respostas - #respostasFalsas + j).."- "
								local verificaquestao = textoEnunciadoRespFalsas 
								if (justificativas and  #justificativas > 0) then
									textoEnunciadoRespFalsas = textoEnunciadoRespFalsas.." (Justificativa: "..justificativas[j]..")";
								end
								print("\n".. textoEnunciadoRespFalsas .. "\n")
								if j == #respostasFalsas then
									textoRespostas[j] = display.newText(textoEnunciadoRespFalsas,50, (H-410)+(i*80), W-60,0, native.systemFont, 25 );
									if atributos.fonteJustificativas then
										textoRespostas[j].size = atributos.fonteJustificativas
									end
									textoRespostas[j].anchorY = 1
									textoRespostas[j].y = H-textoRespostas[j].size - H/20
									textoRespostas[j]:setFillColor( 1, 0, 0 )
									--if PlanoDeFundoLibEA == "preto" then
									--	textoRespostas[j]:setFillColor(1,1,1);
									--end
									if(atributos.corJustificativas) then
										r = atributos.corJustificativas[1]/255; g = atributos.corJustificativas[2]/255; b = atributos.corJustificativas[3]/255
										textoRespostas[j]:setFillColor(r,g,b);
									end	
									textoRespostas[j].anchorX = 0 
									print("Questão ".. verificaquestao .." = ".. textoRespostas[j].y)
								elseif j < #respostasFalsas then
									textoRespostas[j] = display.newText(textoEnunciadoRespFalsas,50, (H-410)+(i*80), W-60,0, native.systemFont, 25 );
									if atributos.fonteJustificativas then
										textoRespostas[j].size = atributos.fonteJustificativas
									end
									textoRespostas[j].anchorY = 1
									textoRespostas[j].y = textoRespostas[j+1].y - textoRespostas[j+1].height
									textoRespostas[j]:setFillColor( 1, 0, 0 )
									--if PlanoDeFundoLibEA == "preto" then
									--	textoRespostas[j]:setFillColor(1,1,1);
									--end
									if(atributos.corJustificativas) then
										r = atributos.corJustificativas[1]/255; g = atributos.corJustificativas[2]/255; b = atributos.corJustificativas[3]/255
										textoRespostas[j]:setFillColor(r,g,b);
									end	
									textoRespostas[j].anchorX = 0 
									print("Questão ".. verificaquestao .." = ".. textoRespostas[j].y)
									if j == 1 then
										textoRespostas[#respostasFalsas+1] = display.newText("A(s) resposta(s) falsa(s): ",50, H-400,W-40,0, native.systemFontBold, 28 );
										if atributos.fonteJustificativas then
											textoRespostas[#respostasFalsas+1].size = atributos.fonteJustificativas
										end
										textoRespostas[#respostasFalsas+1].anchorY = 1
										textoRespostas[#respostasFalsas+1].y = textoRespostas[1].y - textoRespostas[1].height
										textoRespostas[#respostasFalsas+1]:setFillColor( 1, 0, 0 )
										--if PlanoDeFundoLibEA == "preto" then
										--	textoRespostas[#respostasFalsas+1]:setFillColor(1,1,1);
										--end
										if(atributos.corJustificativas) then
											r = atributos.corJustificativas[1]/255; g = atributos.corJustificativas[2]/255; b = atributos.corJustificativas[3]/255
											textoRespostas[#respostasFalsas+1]:setFillColor(r,g,b);
										end
										textoRespostas[#respostasFalsas+1].anchorX = 0;
									end
								end
							end	
							
						elseif (atributos.tipo =='umaEscolha') then
							local textoEnunciadoRespFalsas = "A resposta é: "..respostasFalsas[1].." (Justificativa: "..justificativas[1]..")";
							textoRespostas[1] = display.newText(textoEnunciadoRespFalsas,50, H*0.8359375,W-60,0, native.systemFont, 25 );
							local alturaAntesDeMudarSize = textoRespostas.height
							if atributos.fonteJustificativas then
								textoRespostas[1].size = atributos.fonteJustificativas
							end
							textoRespostas[1].anchorY = 1
							textoRespostas[1].y = H-textoRespostas[1].size - H/20
							textoRespostas[1]:setFillColor( 1, 0, 0 )
							if(atributos.corJustificativas) then
								r = atributos.corJustificativas[1]/255; g = atributos.corJustificativas[2]/255; b = atributos.corJustificativas[3]/255
								textoRespostas[1]:setFillColor(r,g,b);
							end	
							textoRespostas[1].anchorX = 0 
							
						end
					else
						for i=1,#respostasFalsas+1 do
							if textoRespostas[i] then
								textoRespostas[i]:removeSelf()
								textoRespostas[i] = nil
							end
						end
					end
					
			    end	
					return true
			end
			
			textoVerificaQuestoes = display.newText( "Clique para verificar questões...", 60, H-60, native.systemFont, 36 )
			if atributos.fonteVerificaQuestoes then
				textoVerificaQuestoes.size = atributos.fonteVerificaQuestoes
			end
			textoVerificaQuestoes.anchorX=0
			textoVerificaQuestoes:setFillColor( 0, 0.2, 0.13 )
			if PlanoDeFundoLibEA == "preto" then
				textoVerificaQuestoes:setFillColor(1,1,1);
			end
			if(atributos.corVerificaQuestoes) then
				r = atributos.corVerificaQuestoes[1]/255; g = atributos.corVerificaQuestoes[2]/255; b = atributos.corVerificaQuestoes[3]/255
				textoVerificaQuestoes:setFillColor(r,g,b);
			end	
			recttextoVerificaQuestoes = display.newRect(textoVerificaQuestoes.x,textoVerificaQuestoes.y,textoVerificaQuestoes.width,textoVerificaQuestoes.height)
			recttextoVerificaQuestoes.alpha = 0
			recttextoVerificaQuestoes.anchorX = 0
			recttextoVerificaQuestoes.isHitTestable = true -- Only needed if alpha is 0
			recttextoVerificaQuestoes:addEventListener("touch", function() return true end)
			recttextoVerificaQuestoes:addEventListener("tap", function() return true end)
			recttextoVerificaQuestoes:addEventListener('touch', vefificarQuestoes)
		end
		return enunciado, questoes, textoVerificaQuestoes, textoRespostas,imagemTextoVerificaQuestoes,grupoTextoVerificaQuestoes,recttextoVerificaQuestoes
	end
end
M.colocarQuestao = colocarQuestao
--------------------------------------------------
--	COLOCAR VIDEO 								--
--	Funcao responsavel por tocar um Video 		--
--  de acordo com arquivo: (mp4,mov, m4v) 		--
--	ATRIBUTOS: arquivo 	,tipo, largura, altura	--
--	velocidade, url							--
--  *¨tipo = local,player,incorporado			--
--------------------------------------------------
local function colocarVideo(atributos,telas)
	if naoVazio(atributos) then
		local grupoVideo = display.newGroup()
		if(atributos.arquivo or atributos.url) then
			if atributos.url then
				local loading = display.newText("LOADING",W/2,H/2)
				loading:setFillColor(0,0.3,0)
				grupoVideo:insert(loading)
				local function animarLoading()
					if loading.text == "LOADING" then
						loading.text = "LOADING."
					elseif loading.text == "LOADING." then
						loading.text = "LOADING.."
					elseif loading.text == "LOADING.." then
						loading.text = "LOADING..."
					elseif loading.text == "LOADING..." then
						loading.text = "LOADING...."
					elseif loading.text == "LOADING...." then
						loading.text = "LOADING....."
					elseif loading.text == "LOADING....." then
						loading.text = "LOADING"
					end
				end
				local tempoLoading = timer.performWithDelay(300,animarLoading,-1)
			end
			if --[[atributos.tipo == "local" or ]]atributos.tipo == "incorporado" then
				local largura
				local altura
				local velocidade = 10
				local function videoListener(e)
					print("Event phase: " .. e.phase)
					if e.errorCode then
						native.showAlert("Erro!, e.errorMessage", {"OK"})
					end
					if e.phase == "ended" then
						if tempoLoading then
							timer.cancel(tempoLoading)
						end
						if tempoLoading then
							tempoLoading:removeSelf()
						end
						if loading then
							loading:removeSelf() 
						end
						vide0:removeSelf()
						botaOPausar.isVisible = false
						botaOPausar.isHitTestable = false
						botaORodar.isVisible = true
					end
				end
				local function pausarRodarVideo(e)
					if e.target.tipo == "pause" then
						print("tentando pausar o video")
						vide0:pause()
						print("pausou o video")
						botaORodar.isVisible = true
						botaORodar.isHitTestable = true
						botaOPausar.isVisible = false
						botaOPausar.isHitTestable = false
					elseif e.target.tipo == "play" then
						print("tentando rodar o video")
						vide0:play()
						print("rodou o video")
						botaORodar.isVisible = false
						botaORodar.isHitTestable = false
						botaOPausar.isVisible = true
						botaOPausar.isHitTestable = true
					elseif e.target.tipo == "forward" then
						local tempolimite = vide0.currentTime +velocidade
						if vide0.totalTime <= tempolimite then
							vide0:seek(vide0.totalTime)
						else
							local praFrente = vide0.currentTime + velocidade
							vide0:seek(praFrente)
						end
					elseif e.target.tipo == "backward" then
						if vide0.currentTime <= velocidade then
							vide0:seek(0)
						else
							local praTras = vide0.currentTime - velocidade
							vide0:seek(praTras)
						end
					end
				end
				local function passarVideo(e)
					if e.phase == "moved" or e.phase == "stationary" or e.phase == "began" then
						local praFrente = vide0.currentTime + 1
							vide0:seek(praFrente)
					end
				end
				if atributos.largura then
					largura = atributos.largura
				else
					largura = 720
				end
				if atributos.altura then
					altura = atributos.altura
				else
					altura = 720
				end
				if atributos.velocidade then
					velocidade = atributos.velocidade
				else
					velocidade = 5
				end
				vide0 = native.newVideo(W/2,H/2,largura,altura)
				if atributos.tipo == "local" then
					vide0:load(atributos.arquivo,system.ResourceDirectory)
					grupoVideo.tipo = "local"
				elseif atributos.tipo == "incorporado" then
					vide0:load(atributos.url,media.RemoteSource)
					grupoVideo.tipo = "incorporado"
					vide0:play()
				end
				--vide0:addEventListener("video",videoListener)
				--vide0:play()
				vide0.situacao = "executando"
				botaORodar = display.newImageRect("play.png",70,70)
				botaORodar.x,botaORodar.y = display.contentCenterX,display.contentCenterY + (altura/2) + 100
				botaORodar.isVisible = true
				botaORodar.tipo = "play"
				botaOPausar = display.newImageRect("pause.png",70,70)
				botaOPausar.x,botaOPausar.y = W/2,H/2 + (altura/2) + 100
				botaOPausar.tipo = "pause"
				botaOPausar.isVisible = false
				botaOPausar.isHitTestable = false
				botaOForward = display.newImageRect("forward.png",70,70)
				botaOForward.x,botaOForward.y = W/2+120,H/2 + (altura/2) + 100
				botaOForward.tipo = "forward"
				botaOBackward = display.newImageRect("backward.png",70,70)
				botaOBackward.x,botaOBackward.y = W/2-120,H/2 + (altura/2) + 100
				botaOBackward.tipo = "backward"
				botaORodar:addEventListener("tap",pausarRodarVideo)
				botaOPausar:addEventListener("tap",pausarRodarVideo)
				botaOForward:addEventListener("tap",pausarRodarVideo)
				botaOForward:addEventListener("touch",passarVideo)
				botaOBackward:addEventListener("tap",pausarRodarVideo)
				grupoVideo:insert(vide0)
				grupoVideo:insert(botaORodar)
				grupoVideo:insert(botaOPausar)
				grupoVideo:insert(botaOForward)
				grupoVideo:insert(botaOBackward)
				if loading then
					grupoVideo:insert(loading)
				end
				grupoVideo.timer = tempoLoading
				return grupoVideo
			else
				local grupoVideo = display.newGroup()
				local botaoPlay = display.newImageRect("play.png",300,300)
				botaoPlay.x = display.contentCenterX; botaoPlay.y = display.contentCenterY
				if travarOrientacaoLado == true then
					botaoPlay.x = display.contentCenterX; botaoPlay.y = display.contentCenterX-50
				end
				local function rodarVideoNovamente()
					toqueHabilitado=false
					local function oncomplete(event)
						toqueHabilitado=true
						if event.completed then
							criarCursoAux(telas, paginaAtual+1)
							paginaAtual = paginaAtual+1
						end
					end
					local videooow = media.playVideo( atributos.arquivo,system.ResourceDirectory,true,oncomplete)
					if videooow then
						grupoVideo:insert(videooow)
					end
				end
				botaoPlay:addEventListener("tap",rodarVideoNovamente)
				--local function onComplete( event )
				--	print( "Video finalizado!" )
				--	toqueHabilitado=true
				--	
				--end
				--local videooo = media.playVideo( atributos.arquivo,system.DocumentsDirectory,true, onComplete )
				--if videooo then
				--	grupoVideo:insert(videooo)
				--end
				grupoVideo:insert(botaoPlay)
				return grupoVideo
			end
		end
	end
end
M.colocarVideo = colocarVideo
--------------------------------------------------
--	COLOCAR ANIMACAO 							--
--	Funcao responsavel por gerar uma animacao 	--
--  de acordo com as imagens, tempo (ms) e som. --
--  ATRIBUTOS: imagens,tempoPorImagem,som 		--
--------------------------------------------------
local function colocarAnimacao(atributos,telas)

	media.newEventSound( atributos.som, system.ResourceDirectory )
	grupoAnimacao = display.newGroup()
	grupoAnimacao.animacao = display.newGroup()
	grupoAnimacao.tempoCancelado = false
	grupoAnimacao.timer = {}
	local botaoPlay = display.newImageRect("play.png",200,200)
	botaoPlay.anchorY = .5;botaoPlay.anchorX = .5
	if system.orientation == "landscapeRight" then
		botaoPlay.y = display.contentCenterY/1.35
	else
		botaoPlay.y = display.contentCenterY
	end
	botaoPlay.x = display.contentCenterX

	
	grupoAnimacao:insert(botaoPlay)
	local function rodarAnimacao()
		toqueHabilitado = false
		botaoPlay:removeEventListener("tap",rodarAnimacao)
		local imagensAux = {}
		media.playSound(atributos.som)
		--media.stopSound()
		media.playSound(atributos.som)
		
---------------------------------------------
			--[[local function doesFileExist(theFile, path)
				local thePath = path or system.DocumentsDirectory
				local filePath = system.pathForFile(theFile, thePath)
				local results = false

				local file = io.open(filePath, "r")

				--If the file exists, return true
				if file then
					io.close(file)
					results = true
				end

				return results
			end]]
----------------------------------------------
			local imagens = {}
			if atributos.imagens then
				imagens = atributos.imagens 
			elseif atributos.pastaImagens then
				local lfs = require ( "lfs" )
				--local pathAux = system.pathForFile("", system.ResourceDirectory)
				--print ("\n\n\n".. pathAux .. "\n\n\n")
				--[[local pathAux = system.pathForFile('', system.ResourceDirectory)
				if pathAux == nil then
					pathAux = "/data/user/0/com.hotmail.thithous.DEMONSTRATIVO/files/coronaResources"
					if doesFileExist("libEA.lua", pathAux) == false then
						pathAux = "/data/data/com.hotmail.thithous.DEMONSTRATIVO/files/coronaResources"
					end  
				end
				   
				-- path = path .. "/assets/audios"
				pathAux2 = string.gsub( pathAux, 'main.lua', '' )
				print ("\n\n\n".. pathAux .. "\n\n\n")
				
				
				lfs.chdir( pathAux2)
				local path = lfs.currentdir().. "/" .. atributos.pastaImagens
				print (path)
				local pngFiles = {}
				
				for file in lfs.dir ( path ) do
					if string.find( file, ".PNG" ) then
						table.insert( pngFiles, file )
					elseif string.find( file, ".png" ) then
						table.insert( pngFiles, file )
					elseif string.find( file, ".JPG" ) then
						table.insert( pngFiles, file )
					elseif string.find( file, ".jpg" ) then
						table.insert( pngFiles, file )
					elseif string.find( file, ".BMP" ) then
						table.insert( pngFiles, file )
					elseif string.find( file, ".bmp" ) then
						table.insert( pngFiles, file )
					end
				end
				imagens = pngFiles]]
				
				for i = 1, atributos.numeroImagens do
					if atributos.extencao then
						imagens[i] ="(" .. i .. ")." .. atributos.extencao
					else
						imagens[i] ="(" .. i .. ").BMP"
					end
				end
				
				local function alphanumsort(o)-----------------================
				  local function padnum(d) local r = string.match(d, "0*(.+)")-----------------================
					return ("%03d%s"):format(#r, r) end-----------------================
				  table.sort(o, function(a,b)-----------------================
					return tostring(a):gsub("%d+",padnum) < tostring(b):gsub("%d+",padnum) end)-----------------================
				  return o-----------------================
				end-----------------================
				alphanumsort(imagens)-----------------================
				for i=1,#imagens do
					print(imagens[i])
					local aux = imagens[i]
					imagens[i] = atributos.pastaImagens .. "/" .. aux
				end
			end
			for i=1,#imagens do
				print(imagens[i])
			end
			imagemUltimaAux = display.newImage(imagens[#imagens]);
			imagemUltimaAux.anchorY = 0.5
			imagemUltimaAux.anchorX = 0.5
			imagemUltimaAux.isVisible = false
			imagemUltimaAux.isHitTestable = false
			imagemUltimaAux.y = display.contentCenterY
			imagemUltimaAux.x = display.contentCenterX
			imagemUltimaAux.fundoAnimacao = nil
			grupoAnimacao:insert(imagemUltimaAux)
			
			
			for i=1,#imagens do
				toqueHabilitado=false		
				--local listenerTimer = {}
				function listenerTimer()
					if i == 1 then
						if atributos.fundo == "branco" then
							imagemUltimaAux.fundoAnimacao = display.newRect(W/2,H/2,W,H)imagemUltimaAux.fundoAnimacao:setFillColor(1,1,1)
						elseif atributos.fundo == "preto" then
							imagemUltimaAux.fundoAnimacao = display.newRect(W/2,H/2,W,H)imagemUltimaAux.fundoAnimacao:setFillColor(0,0,0)
						else
							imagemUltimaAux.fundoAnimacao = display.newRect(W/2,H/2,W,H)imagemUltimaAux.fundoAnimacao:setFillColor(0,0,0)
						end
						grupoAnimacao:insert(imagemUltimaAux.fundoAnimacao)
						grupoAnimacao:addEventListener("tap",function() return true; end)
						grupoAnimacao:addEventListener("touch",function() return true; end)
					end
					print("Imagem animacao: "..imagens[i]);
					imagensAux[i] = display.newImage(imagens[i]);
					imagensAux[i].anchorY = 0
					--if system.orientation == "landscapeRight" then
					--	imagensAux[i].y = imagemUltimaAux.height*1.35/2
					--else
						imagensAux[i].y = 0
					--end
					imagensAux[i].anchorX = .5; imagensAux[i].anchorY = .5
					imagensAux[i].x = display.contentCenterX
					imagensAux[i].y = display.contentCenterY
					if system.orientation == "landscapeRight" then
						imagensAux[i].rotation = 90
						imagensAux[i].xScale = 1.35; imagensAux[i].yScale = 1.35
					elseif system.orientation == "landscapeLeft" then
						imagensAux[i].rotation = -90
						imagensAux[i].xScale = 1.35; imagensAux[i].yScale = 1.35
					end
					--grupoAnimacao:insert(imagensAux[i])
					
					local auxiliarW = imagensAux[i].width
					local auxiliarH = imagensAux[i].height
					local aux2 = W/imagensAux[i].width
					imagensAux[i].width = aux2*imagensAux[i].width
					imagensAux[i].height = aux2*imagensAux[i].height
					local auxiliarW = imagemUltimaAux.width
					local auxiliarH = imagemUltimaAux.height
					local aux2 = W/imagemUltimaAux.width
					imagemUltimaAux.width = aux2*imagemUltimaAux.width
					imagemUltimaAux.height = aux2*imagemUltimaAux.height
				
					if (i > 1) then
						if grupoAnimacao.tempoCancelado == false then
							imagensAux[i-1]:removeSelf()
						end
						print("Imagem removida: "..imagens[i-1]);
					end
					if (i == #imagens) then
						imagensAux[i]:removeSelf()
						imagemUltimaAux.fundoAnimacao:removeSelf()
						imagemUltimaAux.fundoAnimacao = nil
						toqueHabilitado=true
						imagemUltimaAux.isVisible = true
						imagemUltimaAux.isHitTestable = true
						media.stopSound()
						if atributos.automatico then
							if atributos.automatico == true then
								ead.criarCursoAux(telas,paginaAtual+1)
								paginaAtual = paginaAtual+1
							end
						end
					end	
				end
				
				local tempoPorImagem = atributos.tempoPorImagem
				grupoAnimacao.timer[i] = timer.performWithDelay(i *tempoPorImagem, listenerTimer,1)
			end
			local function reiniciarAnimacao(e)
				--ead.criarCursoAux(telas,paginaAtual)
				e.target:removeEventListener("tap",reiniciarAnimacao)	
				e.target:removeSelf()
				rodarAnimacao()
				return true;
			end
			imagemUltimaAux:addEventListener("tap",reiniciarAnimacao)	
			grupoAnimacao:insert(imagemUltimaAux)
			print("Ultima Imagem "..imagens[#imagens]);
		end
		botaoPlay:addEventListener("tap",rodarAnimacao)
		if atributos.automatico then
			if atributos.automatico == true then
				rodarAnimacao()
			end
		end
		return grupoAnimacao
		
	
end
M.colocarAnimacao = colocarAnimacao
------------------------------------------------------------------------
--- COLOCAR EXERCICIOS														  --
-- atributos: enuciado,camanhoFonte, corFonte, alternativas, corretas,--
-- justificativas, posicaoTexto("centro","topo")					  --
-- para montador: numeroalternativas								  --
------------------------------------------------------------------------

function criarExercicio(atributos)
	if naoVazio(atributos) then
		local imagesAux
		local posicaoTexto
		local textoAlternativas = {}
		local textoEnuciado
		local tamanhoFonte
		local tamanhoFonteAlternativas
		local red; local green; local blue
		if atributos.posicao == "centro" then
			posicaoTexto = H/2
		else
			posicaoTexto = 50
		end
		--Posicao inciais dq questao
		if TemUmaImagem[1] == 1 then
			if TemUmaImagem[3] >= display.contentHeight/2 then
				posicaoTexto = 50;
				print(inicioX,inicioY)
			elseif TemUmaImagem[3] < display.contentHeight/2 then
				posicaoTexto = TemUmaImagem[3] + TemUmaImagem[5];
			end
			print ("TEM UMA IMAGEM")
		end
		if TemUmaImagem[1] == 0 then
			posicaoTexto = 50;
			print ("NÃO TEM UMA IMAGEM")
		end
		if atributos.tamanhoFonte then
			tamanhoFonte = atributos.tamanhoFonte
		else
			tamanhoFonte = 60
		end
		if atributos.corFonte then
			red = atributos.corFonte[1]
			green = atributos.corFonte[2]
			blue = atributos.corFonte[3]
		else
			if PlanoDeFundoLibEA == "branco" then
				red,green,blue = 0,0,0
			else
				red,green,blue = 1,1,1
			end
		end
		if atributos.tamanhoFonteAlternativas then
			tamanhoFonteAlternativas = atributos.tamanhoFonteAlternativas
		else
			tamanhoFonteAlternativas = tamanhoFonte-(tamanhoFonte/3)
		end
		local options = 
		{
			text = "Marque a(s) alternativa(s) correta(s):",     
			x = 20,
			y = posicaoTexto,
			width = 700,
			font = native.systemFont,   
			fontSize = tamanhoFonte
		}
		textoEnunciado = display.newText(options)
		textoEnunciado.anchorX = 0; textoEnunciado.anchorY = 0
		textoEnunciado:setFillColor(red,green,blue)
		if atributos.enunciado then
			textoEnunciado.text = atributos.enunciado
		end
		local optionsAlternativas = 
		{
			text = "Marque a(s) alternativa(s) correta(s):",     
			x = 20,
			y = 100,
			width = 700,
			font = native.systemFont,   
			fontSize = tamanhoFonteAlternativas
		}
		local textoVerifica = display.newText("!Verificar!",0,0,native.systemFont,tamanhoFonte/2)
		textoVerifica:setFillColor(.7,0,0)
		textoVerifica.anchorY = 0
		textoVerifica.x = W/2
		local alternativaMarcada = "nao"
		local somatoriaCertas = 0
		local textoAlertaQuestoesCorretas = "Questão Incorreta!"
		local alert
		local numeroDeMarcadas = 0
		local function onComplete( event )
			if ( event.action == "clicked" ) then
				local i = event.index
				if ( i == 1 ) then
					-- Do nothing; dialog will simply dismiss
				elseif ( i == 2 ) then
					-- Open URL if "Learn More" (second button) was clicked
					if atributos.justificativas then
						local texto = ""
						for k=1,#atributos.justificativas do
							local textoAux = texto
							texto = textoAux .. "\n" .. k .. ") " .. atributos.justificativas[k]
						end
						native.showAlert( "Explicações", texto, {"OK"} )
					else
						native.showAlert( "Explicações", 'Não há necessidade de explicações para esta questão', {"OK"} )
					end
				end
			end
		end
		local function verificarAlternativas()
			print ("tem alternativa marcada? " .. alternativaMarcada)
			if alternativaMarcada == "nao" then
				alert = native.showAlert( "Atenção!", "Marque uma alternativa antes de verificar!", { "OK" }, onComplete )
			elseif alternativaMarcada == "sim" then
				if atributos.corretas then
					if #atributos.corretas == 1 then
						for i=1,#atributos.alternativas do
							print ("i = "..i..", marcado? "..textoAlternativas[i].marcada)
							if textoAlternativas[i].marcada == "sim" and i == atributos.corretas[1] then
								textoAlertaQuestoesCorretas = "CORRETO! PARABÉNS!!"
								alert = native.showAlert( textoAlertaQuestoesCorretas, 'Clique em "Saber Mais.." para ver as explicações das alternativas. Senão pressione "OK".', { "OK", "Saber Mais.." }, onComplete )
								textoAlertaQuestoesCorretas = "Opção Incorreta!"
								somatoriaCertas = 0
								return true
							elseif i == #atributos.alternativas then
								alert = native.showAlert( textoAlertaQuestoesCorretas, 'Clique em "Saber Mais.." para ver as explicações das alternativas. Senão pressione "OK".', { "OK", "Saber Mais.." }, onComplete )
								somatoriaCertas = 0
								return true
							else
							end
						end
					elseif #atributos.corretas > 1 then
						for i=1,#atributos.alternativas do
							if textoAlternativas[i].marcada == "sim" then
								for j=1,#atributos.corretas do
									if i == atributos.corretas[j] then
										local somaAux = somatoriaCertas
										somatoriaCertas = somaAux + 1
									end
								end
							end
						end
						if somatoriaCertas == #atributos.corretas then
							if #atributos.corretas < numeroDeMarcadas then
								local nExcedente = numeroDeMarcadas - #atributos.corretas
								--textoAlertaQuestoesCorretas = "INCORRETO, "..nExcedente.."alternativa(s) marcada(s) incorreta(s)"
							else
								textoAlertaQuestoesCorretas = "CORRETO! PARABÉNS!!"
							end
							alert = native.showAlert( textoAlertaQuestoesCorretas, 'Clique em "Saber Mais.." para ver as explicações das alternativas. Senão pressione "OK".', { "OK", "Saber Mais.." }, onComplete )
							textoAlertaQuestoesCorretas = "Questão Incorreta!"
							somatoriaCertas = 0
						else
							if somatoriaCertas == 1 then
								if #atributos.corretas < numeroDeMarcadas then
									local nExcedente = numeroDeMarcadas - #atributos.corretas
									--textoAlertaQuestoesCorretas = "INCORRETO, "..nExcedente.."alternativa(s) marcada(s) incorreta(s)"
								else
									--textoAlertaQuestoesCorretas = "INCORRETO, Você acertou apenas".. somatoriaCertas .. "alternativa."
								end
								print("numero de marcadas = "..numeroDeMarcadas)
								alert = native.showAlert( textoAlertaQuestoesCorretas, 'Clique em "Saber Mais.." para ver as explicações das alternativas. Senão pressione "OK".', { "OK", "Saber Mais.." }, onComplete )
								textoAlertaQuestoesCorretas = "Questão Incorreta!"
								somatoriaCertas = 0
							elseif somatoriaCertas > 1 or somatoriaCertas == 0 then
								print("numero de marcadas = "..numeroDeMarcadas)
								if #atributos.corretas < numeroDeMarcadas then
									local nExcedente = numeroDeMarcadas - #atributos.corretas
									--textoAlertaQuestoesCorretas = "INCORRETO, "..nExcedente.."alternativa(s) marcada(s) incorreta(s)"
								else
									--textoAlertaQuestoesCorretas = "INCORRETO, Você acertou ".. somatoriaCertas .. "alternativas."
								end
								alert = native.showAlert( textoAlertaQuestoesCorretas, 'Clique em "Saber Mais.." para ver as explicações das alternativas. Senão pressione "OK".', { "OK", "Saber Mais.." }, onComplete )
								textoAlertaQuestoesCorretas = "Questão Incorreta!"
								somatoriaCertas = 0
							end
						end
					end
				end
			end
		end
		textoVerifica:addEventListener("tap",verificarAlternativas)
		if atributos.alternativas then
			for i=1,#atributos.alternativas do
				textoAlternativas[i] = display.newText(optionsAlternativas)
				textoAlternativas[i].text = i.." ( ) "..atributos.alternativas[i]
				textoAlternativas[i].marcada = "nao"
				textoAlternativas[i].anchorX = 0; textoAlternativas[i].anchorY = 0
				textoAlternativas[i]:setFillColor(red,green,blue)
				textoAlternativas[i].y = textoEnunciado.y + textoEnunciado.height+ 50
				
				if i ~= 1 then
					textoAlternativas[i].y = textoAlternativas[i-1].y + textoAlternativas[i-1].height + 20
				end
				if i == #atributos.alternativas then
					textoVerifica.y = textoAlternativas[i].y + textoAlternativas[i].height+10
					
					imagesAux = display.newRect(textoAlternativas[i].x,textoAlternativas[1].y,650,textoVerifica.y-textoAlternativas[1].y)
					imagesAux.anchorX = 0; imagesAux.anchorY = 0
					imagesAux:setFillColor(1,0,0); imagesAux.alpha = 0
					imagesAux.isHitTestable = true
				end
				textoAlternativas[i].i = i 
				textoAlternativas[i].textoOriginal = atributos.alternativas[i]
				if atributos.corretas then
					for j=1,#atributos.corretas do
						if textoAlternativas[i] == atributos.corretas[j] then
							textoAlternativas[i].correta = true
						else
							textoAlternativas[i].correta = false
						end
					end
				end
				local function marcarQuestao(e)
					if e.target.marcada then
						if e.target.marcada == "sim" then
							e.target.marcada = "nao"
							e.target.text = e.target.i.." ( ) ".. e.target.textoOriginal
							e.target.marcado = "nao"
							alternativaMarcada = "nao"
							for i=1,#atributos.alternativas do
								if textoAlternativas[i].marcado == "sim" then
									alternativaMarcada = "sim"
								end
							end
							local numeroAux = numeroDeMarcadas 
							numeroDeMarcadas = numeroAux - 1
						elseif e.target.marcada == "nao" then
							e.target.marcada = "sim"
							e.target.text = e.target.i.." (X) ".. e.target.textoOriginal
							e.target.marcado = "sim"
							alternativaMarcada = "sim"
							local numeroAux = numeroDeMarcadas 
							numeroDeMarcadas = numeroAux + 1
						end
					else
						e.target.marcada = "sim"
						e.target.text = e.target.i.." (X) "..atributos.alternativas[i]
						alternativaMarcada = "sim"
						local numeroAux = numeroDeMarcadas 
						numeroDeMarcadas = numeroAux + 1
					end
					if #atributos.corretas == 1 then
						for i=1,#textoAlternativas do
							if textoAlternativas[i].i ~= e.target.i then
								textoAlternativas[i].text = i.." ( ) ".. textoAlternativas[i].textoOriginal
								textoAlternativas[i].marcada = "nao"
								local numeroAux = numeroDeMarcadas 
								numeroDeMarcadas = numeroAux - 1
							end
						end
					end
					return true
				end
				textoAlternativas[i]:addEventListener("tap",marcarQuestao)
				textoAlternativas[i]:addEventListener("tap",function() return true; end)
			end
			imagesAux:addEventListener("tap",function() return true; end)
			imagesAux:addEventListener("touch",function() return true; end)
		end
		return textoAlternativas, textoEnunciado, textoVerifica, imagesAux
	end
end
M.criarExercicio = criarExercicio
------------------------------------------------------------------
-- INDICE MENU BOTOES --------------------------------------------
-- titulo,alinhamento,tamanhoTitulo,eNegrito,cor				--
-- imagem,largura,altura,opcoes									--
------------------------------------------------------------------
local inicio
local function criarIndiceIrPara(atributos)
		local grupoIndice = display.newGroup()
		if naoVazio(atributos) then
			if atributos.fundo then
				local fundo = display.newImageRect(atributos.fundo,W,H)
				fundo.anchorX=.5;fundo.anchorY=.5
				fundo.x=W/2;fundo.y=H/2
				grupoIndice:insert(fundo)
			end
			local optionsTitulo = 
			{
				text = "",
				x = (W/2),
				y = 30,
				width = W-20,
				height = 0,
				font = native.systemFont,
				fontSize = 40,
				align = "center"
			}
			if(atributos.alinhamento=='esquerda') then
				optionsTitulo.align = "left"
			--ALINHAMENTO DIREITA
			elseif(atributos.alinhamento=='direita') then
				optionsTitulo.align = "right"
			--ALINHAMENTO MEIO
			elseif(atributos.alinhamento=='centro') then
				optionsTitulo.align = "center"
			end
			if atributos.titulo then
				optionsTitulo.text = atributos.titulo
			end
			if(atributos.tamanhoTitulo) then
				optionsTitulo.fontSize = atributos.tamanhoTitulo;
			end
			if(atributos.eNegrito and atributos.eNegrito=='sim') then
				optionsTitulo.font = native.systemFontBold;
			end
			if optionsTitulo.align == "right" then
				local textinho = optionsTitulo.text
				optionsTitulo.text = textinho .. " "
			end
			
			titulodoIndice = display.newText( optionsTitulo ) 
			titulodoIndice:setFillColor( 0, 0.2, 0.13 ) --Verde escuro
			titulodoIndice.y = titulodoIndice.height/2 + 20
			grupoIndice:insert(titulodoIndice)
			if(atributos.cor) then
				local r = atributos.cor[1]/255; local g = atributos.cor[2]/255; local b = atributos.cor[3]/255
				if atributos.titulo then
					titulodoIndice:setFillColor(r,g,b);
				end
			end
			optionsOpcoes = {
				x= W/2,
				y= titulodoIndice.y + titulodoIndice.height + 200,
				width = 400,
				height = 150
			}
			if atributos.largura then
				optionsOpcoes.width = atributos.largura
			end
			if atributos.altura then
				optionsOpcoes.height = atributos.altura
			end
			local botao = {}
			local function handleButtonEvent(e)
				grupoIndice:removeSelf()
				print(atributos.opcoes[e.target.numero])
				local opcao = require (atributos.opcoes[e.target.numero])
				opcao.criarTela()
				local botaoInicio = widget.newButton(
				{
					width = 200,
					height = 50,
					defaultFile = "botaoPadrao.png",
					label = "INÍCIO",
					fontSize = 30,
					x = W/2,
					y = H-25
				})
				local function criarBotaoInicio()
					
					ead.destruirCursoAux(Telas,1)
					botaoInicio:removeSelf()
				end
				botaoInicio:addEventListener("tap",criarBotaoInicio)
			end
			local TamanhoDaFonte = 40
			if atributos.tamanhoFonteBotao then
				TamanhoDaFonte = atributos.tamanhoFonteBotao
			end
			local arquivoPadrao = "botaoPadrao.png"
			if atributos.opcoes then
				if atributos.imagem then
					arquivoPadrao = atributos.imagem
				end
				for i=1,#atributos.opcoes do
					botao[i] = widget.newButton(
					{
						width = optionsOpcoes.width,
						height = optionsOpcoes.height,
						defaultFile = arquivoPadrao,
						label = atributos.opcoes[i],
						fontSize = TamanhoDaFonte,
						--onRelease = handleButtonEvent(i)
					})
					
					botao[i].x = optionsOpcoes.x
					botao[i].y = optionsOpcoes.y
					botao[i].numero = i
					botao[i]:addEventListener("tap",handleButtonEvent)
					grupoIndice:insert(botao[i])
					optionsOpcoes.y = botao[i].y+botao[i].height+100
				end
			end
		end
		return grupoIndice
end
M.criarIndiceIrPara = criarIndiceIrPara
--------------------------------------------------
--	COLOCAR PLANO DE FUNDO						--
--	Funcao responsavel por colocar um plano de 	--
--  fundo em todas as telas.					--
--  ATRIBUTOS: cor, arquivo 					--
--------------------------------------------------
local function colocarPlanoDeFundo(atributos)
	if naoVazio(atributos) then
		if (atributos.cor) then
			if(atributos.cor=='branco') then
				display.setDefault( "background", 1, 1, 1 )
				PlanoDeFundoLibEA = "branco"
			end
			if(atributos.cor=='preto') then
				display.setDefault( "background", 0, 0, 0 )
				PlanoDeFundoLibEA = "preto"
			end
			if(atributos.cor=='azul') then
				display.setDefault( "background", 0, 0, 1 )
				PlanoDeFundoLibEA = "azul"
			end
			if(atributos.cor=='vermelho') then
				display.setDefault( "background", 1, 0, 0 )
				PlanoDeFundoLibEA = "vermelho"
			end
			if(atributos.cor=='verde') then
				display.setDefault( "background", 0, 1, 0 )
				PlanoDeFundoLibEA = "verde"
			end

		end

		if(atributos.arquivo) then
			kimagemFundok = display.newImage(atributos.arquivo)
			kimagemFundok.anchorX=0;
			kimagemFundok.anchorY=0;
			kimagemFundok.width=W;
			kimagemFundok.height=H;
			PlanoDeFundoLibEA = "branco"
			GRUPOPLANODEFUNDO:insert(kimagemFundok)
			local function girarTelaOrientacaoPlanoDeFundo()
				print(GRUPOPLANODEFUNDO.anchorX)
				print(GRUPOPLANODEFUNDO)
				if system.orientation == "landscapeLeft" then
					GRUPOPLANODEFUNDO.rotation = 270
					GRUPOPLANODEFUNDO.xScale = 1.5
					GRUPOPLANODEFUNDO.yScale = 1.5
					GRUPOPLANODEFUNDO.y = H-100
					GRUPOPLANODEFUNDO.x = 0
					GRUPOPLANODEFUNDO.tipo = "landscapeLeft"
					print("\n\nLEFT\n\n")
				elseif system.orientation == "landscapeRight" then
					if system.getInfo( "platform" ) == "win32" then--win32
						GRUPOPLANODEFUNDO.rotation = 0
						GRUPOPLANODEFUNDO.y = 0
						GRUPOPLANODEFUNDO.x = 0
						GRUPOPLANODEFUNDO.tipo = "landscapeRight"
					else
						GRUPOPLANODEFUNDO.rotation = 90
						GRUPOPLANODEFUNDO.xScale = 1.5
						GRUPOPLANODEFUNDO.yScale = 1.5
						GRUPOPLANODEFUNDO.y = 100
						GRUPOPLANODEFUNDO.x = W
						GRUPOPLANODEFUNDO.tipo = "landscapeRight"
					end
					print("\n\nRIGHT\n\n")
				elseif system.orientation == "portrait" then
					GRUPOPLANODEFUNDO.rotation = 0
					GRUPOPLANODEFUNDO.xScale = 1
					GRUPOPLANODEFUNDO.yScale = 1
					GRUPOPLANODEFUNDO.x = 0
					GRUPOPLANODEFUNDO.y = 0
					GRUPOPLANODEFUNDO.tipo = "portrait"
					print("\n\nPORTRAIT\n\n")
				end
			end
			if travarOrientacaoLado == true then
				system.orientation = "landscapeRight"-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
				girarTelaOrientacaoPlanoDeFundo()-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
			else
				Runtime:addEventListener("orientation",girarTelaOrientacaoPlanoDeFundo)-- arrumar!!!!!!!!!!!!!!!!!!!!!!!!!
			end
		elseif (kimagemFundok) then
			kimagemFundok:removeSelf()
		end
	end
end
M.colocarPlanoDeFundo = colocarPlanoDeFundo
------------------------------------------------------------------
-- CRIAR PAGINACAO 			               						--
-- Cria a paginacao para alteracao de telas para direita ou     --
-- para esquerda. A interface de paginacao fica disponivel em   --
-- todas telas. E nao é permitido alternar de paginas enquanto  --
-- houver uma animacao em andamento.  							--
------------------------------------------------------------------
local function  criarPaginacao(telas,pagina)
	Interfacexx = display.newGroup()
	
	local botaoEsquerdo = display.newRect(0,0,W/4,H)
	botaoEsquerdo:setFillColor(0,0,0)
	botaoEsquerdo.anchorX=0
	botaoEsquerdo.anchorY=0
	botaoEsquerdo.isVisible = false
	botaoEsquerdo.isHitTestable = true
	botaoEsquerdo.alpha = 0.05
	Interfacexx:insert(botaoEsquerdo)
botaoEsquerdo:setFillColor(1,0,0)
	local botaoDireito = display.newRect(0,0,W/4,H)
	botaoDireito:setFillColor(0,0,0)
	botaoDireito.x = W - (botaoDireito.width/2); botaoDireito.y = H/2;
	botaoDireito.isVisible = false
	botaoDireito.isHitTestable = true
	botaoDireito.alpha = 0.05
	Interfacexx:insert(botaoDireito)
botaoDireito:setFillColor(1,0,0)
	local function passarPaginaDireita(e)
	    print("PAGINA: "..paginaAtual)
	    if(paginaAtual<#telas and toqueHabilitado) then
			if TemUmaImagem[1] then
				TemUmaImagem[2] = 0
				TemUmaImagem[3] = 0
				TemUmaImagem[4] = 0
				TemUmaImagem[5] = 0
				TemUmaImagem[1] = 0
			end
	        paginaAtual=paginaAtual+1
	        print("foi para: "..paginaAtual.." de "..#telas)
	        criarCursoAux(telas, paginaAtual)
			if GRUPOGERAL.grupoZoom then
				GRUPOGERAL.grupoZoom:removeSelf()
			end
			--GRUPOGERAL.x,GRUPOGERAL.y = 0,0
			girarTelaOrientacao(GRUPOGERAL)
	    end
		return true
	end
	--M.passarPaginaDireita = passarPaginaDireita

	local function passarPaginaEsquerda(e)
	    print("PAGINA: "..paginaAtual)
			if(paginaAtual<=#telas and paginaAtual>1 and toqueHabilitado) then
				if TemUmaImagem[1] then
					TemUmaImagem[2] = 0
					TemUmaImagem[3] = 0
					TemUmaImagem[4] = 0
					TemUmaImagem[5] = 0
					TemUmaImagem[1] = 0
				end
				paginaAtual=paginaAtual-1
				print("voltou para: "..paginaAtual.." de "..#telas)
				criarCursoAux(telas, paginaAtual)
				if GRUPOGERAL.grupoZoom then
					GRUPOGERAL.grupoZoom:removeSelf()
				end
				--GRUPOGERAL.x,GRUPOGERAL.y = 0,0
				girarTelaOrientacao(GRUPOGERAL)
			end
		return true
	end
	--M.passarPaginaEsquerda = passarPaginaEsquerda
	local function girarTelaOrientacaoBotaoInterface()
			print(Interfacexx.anchorX)
			print(Interfacexx.anchorY)
			if system.orientation == "landscapeRight" then
				if system.getInfo( "platform" ) == "win32" then--win32
					Interfacexx.tipo = "landscapeRight"
					print("\n\nLEFT\n\n")
				else
					if travarOrientacaoLado == true then
						botaoDireito.x=90
						botaoEsquerdo.x = W-60
					else
						botaoDireito:removeEventListener("tap", passarPaginaDireita)
						botaoEsquerdo:removeEventListener("tap", passarPaginaEsquerda)
						botaoDireito:removeEventListener("tap", passarPaginaEsquerda)
						botaoEsquerdo:removeEventListener("tap", passarPaginaDireita)
						botaoDireito.x= W
					end
					Interfacexx.rotation = 270
					Interfacexx.y = display.contentHeight/2 + (Interfacexx.width/2)*1.5
					Interfacexx.x = 0
					Interfacexx.xScale = 1.5
					Interfacexx.yScale = 1.5
					Interfacexx.tipo = "landscapeRight"
					Interfacexx.anchorX = 0
					Interfacexx.anchorY = 0
					if travarOrientacaoLado ~= true then
						botaoDireito:addEventListener("tap", passarPaginaEsquerda)
						botaoEsquerdo:addEventListener("tap", passarPaginaDireita)
					end
					print("\n\nLEFT\n\n")
				end
			elseif system.orientation == "landscapeLeft" then
				botaoDireito:removeEventListener("tap", passarPaginaDireita)
				botaoEsquerdo:removeEventListener("tap", passarPaginaEsquerda)
				botaoDireito:removeEventListener("tap", passarPaginaEsquerda)
				botaoEsquerdo:removeEventListener("tap", passarPaginaDireita)
				botaoDireito.x=W
				Interfacexx.rotation = 90
				Interfacexx.y = display.contentHeight/2 - (Interfacexx.width/2)*1.5
				Interfacexx.x = W
				Interfacexx.xScale = 1.5
				Interfacexx.yScale = 1.5
				Interfacexx.anchorX = 0
				Interfacexx.anchorY = 0
				botaoDireito:addEventListener("tap", passarPaginaEsquerda)
				botaoEsquerdo:addEventListener("tap", passarPaginaDireita)
				Interfacexx.tipo = "landscapeLeft"
				print("\n\nRIGHT\n\n")
			elseif system.orientation == "portrait" then
				botaoDireito.x=W-botaoDireito.width/2
				botaoDireito:removeEventListener("tap", passarPaginaDireita)
				botaoEsquerdo:removeEventListener("tap", passarPaginaEsquerda)
				botaoDireito:removeEventListener("tap", passarPaginaEsquerda)
				botaoEsquerdo:removeEventListener("tap", passarPaginaDireita)
				Interfacexx.rotation = 0
				Interfacexx.xScale = 1
				Interfacexx.yScale = 1
				Interfacexx.x = 0
				Interfacexx.y = 0
				Interfacexx.tipo = "portrait"
				Interfacexx.anchorX = .5
				Interfacexx.anchorY = .5
				botaoDireito:addEventListener("tap", passarPaginaDireita)
				botaoEsquerdo:addEventListener("tap", passarPaginaEsquerda)
				print("\n\nPORTRAIT\n\n")
			end
	end
	if travarOrientacaoLado == true then
		system.orientation = "landscapeRight"-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
		girarTelaOrientacaoBotaoInterface()-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
	else
		Runtime:addEventListener("orientation",girarTelaOrientacaoBotaoInterface)-- arrumar!!!!!!!!!!!!!!!!!!!!!!!!!
	end
	--Define Pagina Atual
	paginaAtual=pagina
	botaoDireito:addEventListener("tap", passarPaginaDireita)
	botaoEsquerdo:addEventListener("tap", passarPaginaEsquerda)
end
M.criarPaginacao = criarPaginacao
----------------------------------------------------------------------
--	COLOCAR INTERFACE BOTAO												--
--	Funcao responsavel por criar um botao 							--
--  de acordo com as opcoes desejadas e acoes pre-definidas			--
--  ATRIBUTOS: fundo,titulo,altura,comprimento,x,y,*posicao,*acao 	--
--  *Posicao: base, centro, topo 	  								--
--  *Acoes: iniciaCurso, iniciaPagina  								--
----------------------------------------------------------------------
local function criarBotaoIndice(atributos,telas)
	-- DEFINE ATRIBUTOS DEFAULT
	atributos.acao = "BotaoIndice"
	if atributos == nil then
		atributos = {}
		atributos.titulo = {}
	end 
	if atributos.arquivo == nil then 
		atributos.arquivo = "fundo-azul.png"
	end
	-- ACAO DO BOTAO
	local function handleButtonEvent( event )
		print("ACIONOU O BOTAO INDICE!!!")
		if event.phase == "began" then
			return true
		elseif ( "ended" == event.phase ) then
			print( "Botao pressionado: "..atributos.acao )
			timer.performWithDelay(1,function() verificaAcaoBotao("indice",telas) end,1)
			if GRUPOGERAL.grupoZoom then
				GRUPOGERAL.grupoZoom:removeSelf()
			end
			foiclicado = false
			return true
		end
		return true
	end
	if atributos.titulo then
		if atributos.titulo.tamanho then
			TamanhoDaFonte = atributos.titulo.tamanho
		else
			TamanhoDaFonte = 40
		end
	end
	if display.contentWidth > display.contentHeight then
		TamaNhoBotao = display.contentWidth
	else
		TamaNhoBotao = display.contentHeight
	end
	local altura = 70
	local largura = 70
	if atributos.altura then
		altura =atributos.altura;
	end
	--PARAMETRO COMPRIMENTO
	if atributos.comprimento then
		largura =atributos.comprimento;
	end
	local botao = widget.newButton(
    {
        height = altura,
        width = largura,
        defaultFile = atributos.arquivo,
		overFile = atributos.fundoDown,
        label = "",
		fontSize = TamanhoDaFonte,
        onEvent = handleButtonEvent
		
    })
	botao.anchorX = 0; botao.anchorY = 0
	botao.x = W/2-botao.width/2
	botao.y = H-botao.height
	botao.alpha = 0.8
	if atributos.posicaoY then
		if atributos.posicaoY == "topo" then
			botao.y = 0
		elseif atributos.posicaoY == "base" then
			botao.y = H-botao.height-20
		end
	end
	if atributos.posicaoX then
		if atributos.posicaoX == "esquerda" then
			botao.x = W/4-botao.width/2
		elseif atributos.posicaoX == "direita" then
			botao.x = 2*W/3-botao.width/2
		elseif atributos.posicaoX == "meio" then
			botao.x = display.contentCenterX-botao.width/2
		end
	end
	--Runtime:addEventListener("enterFrame",function()if paginaAtual == 1 or paginaAtual == 2 then botao.isVisible = false;else botao.isVisible = true;end;end)
    --PARAMETRO TITULO
	if atributos.titulo then
		botao:setLabel( atributos.titulo.texto )
	end
	--PARAMETRO FUNDO
	botao.setDefaultFile =atributos.arquivo
	botao.setOverFile =atributos.fundoDown
	--PARAMETRO ALTURA
	
	--POSICAO X, Y
	if(atributos.x) then
		botao.x = atributos.x;
	end
	if(atributos.y) then
		botao.y = atributos.y;
	end
	--POSICAO CENTRO
	if(atributos.posicao=='centro') then
		botao.x = display.contentCenterX
		botao.y = display.contentCenterY
	end
	--POSICAO TOPO
	if(atributos.posicao=='topo') then
		botao.x = (W/2)-225
	end
	--POSICAO BASE
	if(atributos.posicao=='base') then
		botao.x = (W/2)-225
		botao.y = H - (botao.height/2)
	end   
	if atributos.titulo then
		botao.fontSize = 40
	end
	print("largura = "..largura..", altura = "..altura)
		local function girarTelaOrientacaoBotaoIndice()
			print("largura = "..largura..", altura = "..altura..", tipo =")
			if system.orientation == "landscapeRight" then
				if system.getInfo( "platform" ) == "win32" then --win32
					botao.rotation = 0
					botao.y = W - botao.width*1.5
					botao.x = botao.height*1.5
					botao.xScale = 1.5
					botao.yScale = 1.5
					if atributos.posicaoY then
						if atributos.posicaoY == "topo" then
							botao.y = 0
						elseif atributos.posicaoY == "base" then
							botao.y = H-botao.height*1.5-20
						end
					end
					if atributos.posicaoX then
						if atributos.posicaoX == "esquerda" then
							botao.x = W/4-(botao.width*1.5)/2
						elseif atributos.posicaoX == "direita" then
							botao.x = 2*W/3-(botao.width*1.5)/2
						elseif atributos.posicaoX == "meio" then
							botao.x = display.contentCenterX-botao.width*1.5/2
						end
					end
					botao.tipo = "portrait"
					
					print("\n\nPORTRAIT\n\n")
				else
					botao.rotation = 90
					aux = botao.y
					botao.y = W - botao.width*1.5
					botao.x = botao.height*1.5
					botao.xScale = 1.5
					botao.yScale = 1.5
					if atributos.posicaoX then
						if atributos.posicaoX == "esquerda" then
							botao.y = H/4-(botao.width*1.5)/2
						elseif atributos.posicaoX == "direita" then
							botao.y = 2*H/3-(botao.width*1.5)/2
						elseif atributos.posicaoX == "meio" then
							botao.y = display.contentCenterY-botao.width*1.5/2
						end
					end
					if atributos.posicaoY then
						if atributos.posicaoY == "topo" then
							botao.x = W
						elseif atributos.posicaoY == "base" then
							botao.x = botao.height*1.5+10
						end
					end
					botao.tipo = "landscapeRight"
					print("\n\nLEFT\n\n")
				end
			elseif system.orientation == "landscapeLeft" then
				botao.rotation = 270
				botao.y = W- botao.width*1.5/2
				botao.x = botao.y - botao.width*1.5/2
				botao.xScale = 1.5
				botao.yScale = 1.5
				if atributos.posicaoX then
					if atributos.posicaoX == "direita" then
						botao.y = H/4+(botao.width*1.5)/2
					elseif atributos.posicaoX == "esquerda" then
						botao.y = 3*H/4+(botao.width*1.5)/2
					elseif atributos.posicaoX == "meio" then
						botao.y = display.contentCenterY+botao.width*1.5/2
					end
				end
				if atributos.posicaoY then
					if atributos.posicaoY == "topo" then
						botao.x = 0
					elseif atributos.posicaoY == "base" then
						--botao.x = botao.height/2+10
						botao.x = W-botao.height*1.5 - 10
					end
				end
				botao.tipo = "landscapeLeft"
				print("\n\nRIGHT\n\n")
			elseif system.orientation == "portrait" then
				botao.rotation = 0
				botao.x = W/2-botao.width/2
				botao.y = H - botao.height
				botao.xScale = 1
				botao.yScale = 1
				if atributos.posicaoY then
					if atributos.posicaoY == "topo" then
						botao.y = 0
					elseif atributos.posicaoY == "base" then
						botao.y = H-botao.height-20
					end
				end
				if atributos.posicaoX then
					if atributos.posicaoX == "esquerda" then
						botao.x = W/4-botao.width/2
					elseif atributos.posicaoX == "direita" then
						botao.x = 2*W/3-botao.width/2
					elseif atributos.posicaoX == "meio" then
						botao.x = display.contentCenterX-botao.width/2
					end
				end
				botao.tipo = "portrait"
				
				print("\n\nPORTRAIT\n\n")
			elseif system.orientation == "portraitUpsideDown" then
				--botao.xScale = 1
				--botao.yScale = 1
				botao.tipo = "portraitUpsideDown"
			end
			local opa = display.newGroup()
			opa:insert(botao)
			botao:addEventListener("tap",function() return true; end)
		end
		if travarOrientacaoLado == true then
			system.orientation = "landscapeRight"-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
			girarTelaOrientacaoBotaoIndice()-- deletar!!!!!!!!!!!!!!!!!!!!!!!!!
		else
			Runtime:addEventListener("orientation",girarTelaOrientacaoBotaoIndice)-- arrumar!!!!!!!!!!!!!!!!!!!!!!!!!
		end
		botao:addEventListener("tap",function() return true; end)
		local function habilitaDesabilitaMenu()
			if toqueHabilitado == false then
				botao.isVisible = false
			elseif toqueHabilitado == true then
				botao.isVisible = true
			end
		end
		Runtime:addEventListener("enterFrame",habilitaDesabilitaMenu)
	return botao
end
M.criarBotaoIndice = criarBotaoIndice

local function escolherOrientacao(atributo)
	if atributo then
		if atributo == "deitado" then
			travarOrientacaoLado = true
		elseif atributo == "padrao" then
			travarOrientacaoLado = false
		end
	end
end
M.escolherOrientacao = escolherOrientacao

local INTERFACEX;
function criarCurso(telas, pagina)
	ead.criarPaginacao(telas, pagina)
	ead.criarCursoAux(telas, pagina)
	
end
M.criarCurso = criarCurso

if  system.getInfo( "platform" ) == "win32" then
				local telaMovedora = display.newRect(0,0,0,0)
				telaMovedora.width = W;telaMovedora.height = 5*H
				telaMovedora.x = W/2;telaMovedora.y = H/2
				telaMovedora:setFillColor(1,0,0)
				telaMovedora.alpha = 0; telaMovedora.isHitTestable = true
				GRUPOGERAL:insert(telaMovedora)
				function MoverATela(e)
					print("\nlimite = "..LimiteTelaIndice.."\n")
					if e.phase == "began" then
						toqueY = e.y
						targetY = e.target.y
						if e.target.som1 then
							targetY2 = e.target.som1.y
						end
					end
					if e.phase == "moved" then
						toqueHabilitado = false
						e.target.y = e.y - toqueY + targetY
						if e.target.y > 0 then
							e.target.y = 0
						end
						if e.target.y < -LimiteTelaIndice +750  then
							e.target.y = -LimiteTelaIndice +750
						end
						if e.target.som1 then
							print(e.target.som1.y)
							print(e.target.som1.y)
							print(e.target.som1.y)
							e.target.som1.y = -e.y + (toqueY + targetY2)
							e.target.som2.y = -e.y + (toqueY + targetY2)
							if e.target.som1.y < 0 then
								e.target.som1.y = 0
								e.target.som2.y = 0
							end
							if e.target.som1.y > LimiteTelaIndice - 750 then
								e.target.som1.y = LimiteTelaIndice - 750
								e.target.som2.y = LimiteTelaIndice - 750
							end
						end
					end
					if e.phase == "ended" then
						toqueHabilitado = true
					end
					return true
				end
			GRUPOGERAL:addEventListener("touch",MoverATela)
else
				local telaMovedora = display.newRect(0,0,0,0)
				telaMovedora.width = W;telaMovedora.height = 5*H
				telaMovedora.x = W/2;telaMovedora.y = H/2
				telaMovedora:setFillColor(1,0,0)
				telaMovedora.alpha = 0; telaMovedora.isHitTestable = true
				GRUPOGERAL:insert(telaMovedora)
				function MoverATela(e)
					print("\nlimite = "..LimiteTelaIndice.."\n")
					if e.phase == "began" then
						if GRUPOGERAL.tipo == "landscapeLeft" or GRUPOGERAL.tipo == "landscapeRight" then
							toqueY = e.x
							targetY = e.target.x
						else
							toqueY = e.y
							targetY = e.target.y
						end
					end
					if e.phase == "moved" then
						toqueHabilitado = false
						if GRUPOGERAL.tipo == "landscapeLeft" then
							if toqueY then
								e.target.x = e.x - toqueY + targetY
								if e.target.x > 0 then
									e.target.x = 0
								end
								if e.target.x < -LimiteTelaIndice then
									e.target.x = -LimiteTelaIndice
								end
							end
						elseif GRUPOGERAL.tipo == "landscapeRight" then
							if toqueY then
								e.target.x = e.x - toqueY + targetY
								if e.target.x < 720 then
									e.target.x = 720
								end
								if e.target.x > LimiteTelaIndice*1.5 then
									e.target.x = LimiteTelaIndice*1.5
								end
							end
						else
							if toqueY then
								e.target.y = e.y - toqueY + targetY
								if e.target.y > 0 then
									e.target.y = 0
								end
								if e.target.y < -LimiteTelaIndice +1280 then
									e.target.y = -LimiteTelaIndice +1280
								end
							end
						end
					end
					if e.phase == "ended" then
						toqueHabilitado = true
					end
					return true
				end
			GRUPOGERAL:addEventListener("touch",MoverATela)
end	

	--atributos = titulo,tamanho,corTitulo,imagem,fundo,posicao,alinhamento,eNegrito
	
return M;


				
--[[
function checkAppExixts()
	local platform = system.getInfo( "platformName" )
	local storestring = system.getInfo( "targetAppStore")
	local appinstalled = false
	 
	 
	local function getappfromstore()
		local options =
		{
		 
		iOSAppId = "xxxxxxxxxx", 
		nookAppEAN = "xxxxxxxxxxxxxxxx",
		androidAppPackageName = "com.icyspark.bargainhunter",
		supportedAndroidStores = {storestring},
		}
		native.showPopup("appStore", options)
	end
	 
	 
	 
	if platform == "win32" then
		local appIcon = display.newImage("android.app.icon://com.icyspark.bargainhunter",160,-200)
		if appIcon then
			-- App is installed.
			display.remove(appIcon)
			appIcon = nil
			appinstalled = true
			 
		else
			-- App is not installed.
			appinstalled = false
			 
		end
	 
		local otherappbutton = display.newRect(sceneGroup,160,240,50,50)
		otherappbutton:setFillColor(0.5)
		 
		 
		local function clickbanner(self,e)
			-- button listener for when you press the button to either load other app or get it from store
			if e.phase == "began" then
				self:setFillColor(0.88)
			elseif e.phase == "ended" then
				self:setFillColor(0.5)
				if platform == "win32" then
					if appinstalled == true then
						if not system.openURL("bargainhunter://") then
							getappfromstore()
							--print("App Not Installed")
							end
						else
							getappfromstore()
						end
					elseif platform == "iPhone OS" then
						if not system.openURL("bargainhunter://") then
						getappfromstore()
					end
				end
			end
			return true
		end
		 
		 
		 
		otherappbutton.touch = clickbanner
		otherappbutton:addEventListener("touch")
	end
end

checkAppExixts()]]