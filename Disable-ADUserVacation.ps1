# =========================================================================
# CONFIGURAÇÕES MANUAIS
# =========================================================================

# 1. Insira o seu domínio manualmente aqui (Ex: "meudominio.local")
$Dominio = "SEUDOMINIO.COM"

# 2. [ ANEXAR PLANILHA ] 
# Insira o caminho completo do seu arquivo CSV entre as aspas abaixo
$CaminhoPlanilha = "C:\Caminho\Para\Sua\PlanilhaDeFerias.csv"

# =========================================================================

# Importa o módulo do Active Directory necessário para os comandos
Import-Module ActiveDirectory

# Verifica se a planilha existe no caminho especificado
if (-Not (Test-Path $CaminhoPlanilha)) {
    Write-Host "Erro: A planilha não foi encontrada no caminho indicado!" -ForegroundColor Red
    Exit
}

# Lê o arquivo CSV (Altere o -Delimiter para "," se o seu CSV for separado por vírgula)
$Usuarios = Import-Csv -Path $CaminhoPlanilha -Delimiter ";"

Write-Host "Iniciando o processamento de férias..." -ForegroundColor Cyan

foreach ($User in $Usuarios) {
    $Login = $User.Usuario
    
    # Variáveis para armazenar as datas convertidas
    $DataInicioBR = $User.DataInicio
    $DataTerminoBR = $User.DataTermino

    # Inverte a Data de Início (De MM/DD/AAAA para DD/MM/AAAA)
    if ($DataInicioBR -match "/") {
        $partesI = $DataInicioBR.Split("/")
        # Pega o Dia (índice 1) e o Mês (índice 0)
        $DataInicioBR = "$($partesI[1])/$($partesI[0])"
        if ($partesI.Count -gt 2) { $DataInicioBR += "/$($partesI[2])" }
    }

    # Inverte a Data de Término (De MM/DD/AAAA para DD/MM/AAAA)
    if ($DataTerminoBR -match "/") {
        $partesT = $DataTerminoBR.Split("/")
        # Pega o Dia (índice 1) e o Mês (índice 0)
        $DataTerminoBR = "$($partesT[1])/$($partesT[0])"
        if ($partesT.Count -gt 2) { $DataTerminoBR += "/$($partesT[2])" }
    }

    # Monta a string da descrição conforme solicitado
    $Descricao = "Ferias($DataInicioBR ate $DataTerminoBR)"

    try {
        # 1. Desabilita o usuário no domínio especificado
        Disable-ADAccount -Identity $Login -Server $Dominio -ErrorAction Stop
        
        # 2. Atualiza o campo descrição
        Set-ADUser -Identity $Login -Description $Descricao -Server $Dominio -ErrorAction Stop
        
        Write-Host "[SUCESSO] Usuário $Login desabilitado. Descrição: $Descricao" -ForegroundColor Green
    }
    catch {
        Write-Host "[ERRO] Falha ao processar o usuário $Login : $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "Processamento concluído!" -ForegroundColor Cyan
