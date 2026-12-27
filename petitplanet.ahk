#Requires AutoHotkey v2.0
#SingleInstance Force

SendMode "Input"

; ==================================
; CONFIGURAÇÕES
; ==================================

tempoTile := 267          ; ms segurando a tecla por tile
tempoVirar := 50          ; toque curto: vira sem andar
pausa := 400              ; espera entre as ações
tempoClique := 2500       ; ms segurando o botão esquerdo
tempoColeta := 1000       ; ms segurando F

totalRepeticoes := 30     ; quantas vezes o ciclo se repete
repeticoesPorBloco := 10  ; a cada quantos ciclos roda a ação extra

executando := false

; ==================================
; FUNÇÕES BASE
; ==================================

Pressionar(tecla, duracao) {
    Send "{" tecla " down}"
    Sleep duracao
    Send "{" tecla " up}"
}

Virar(tecla) {
    global tempoVirar
    Pressionar(tecla, tempoVirar)
}

Andar(tecla, tiles) {
    global tempoTile
    Pressionar(tecla, tempoTile * tiles)
}

SegurarClique() {
    global tempoClique
    Click "Left Down"
    Sleep tempoClique
    Click "Left Up"
}

SoltarTudo() {
    Send "{w up}{a up}{s up}{d up}{f up}{z up}"
    Click "Left Up"
}

; ==================================
; AÇÕES
; ==================================

; Um ciclo completo. As direções vêm de fora.
Ciclo(dirAndar, dirOlhar) {
    global pausa, tempoColeta

    Virar(dirAndar)
    Sleep pausa
    Andar(dirAndar, 2)
    Sleep pausa
    Virar(dirOlhar)
    Sleep pausa
    SegurarClique()
    Sleep pausa * 1.5
    Pressionar("f", tempoColeta)
    Sleep pausa
}

; Ação extra ao fim de cada bloco
AcaoDoBloco() {
    global pausa

    Pressionar("z", 50)
    Sleep pausa * 3
}

ExecutarSequencia(dirAndar, dirOlhar) {
    global totalRepeticoes, repeticoesPorBloco, pausa, tempoColeta


    SegurarClique()
    Sleep pausa * 1.5
    Pressionar("f", tempoColeta)
    Sleep pausa
    
    Loop totalRepeticoes {
        Ciclo(dirAndar, dirOlhar)

        if Mod(A_Index, repeticoesPorBloco-1) = 0
            AcaoDoBloco()
    }
}

; ==================================
; CONTROLES
; ==================================

; Inicia a sequência com as direções informadas
Iniciar(dirAndar, dirOlhar) {
    global executando

    if executando
        return

    executando := true

    try {
        ExecutarSequencia(dirAndar, dirOlhar)
    }
    finally {
        SoltarTudo()
        executando := false
    }
}

h::Iniciar("a", "s")   ; anda para a esquerda, olha para baixo
j::Iniciar("d", "w")   ; anda para a direita, olha para cima

; Parada de emergência: solta tudo e reinicia o script
^F2:: {
    SoltarTudo()
    Reload
}
; Liberar teclas e fechar o script
F12::{
    SoltarTudo
    ExitApp
}
