# Guia do usuário

Bem-vindos ao gerenciador de banco de questões!

A leitura deste guia é importante, pois esclarece alguns pontos pertinentes para o bom uso do gerenciador. O trabalho segue quatro passos, que aparecem como cartões na página inicial: **criar seu banco**, **escrever questões**, **montar a prova** e **corrigir** a prova offline. Para voltar à página inicial de qualquer tela, clique em **GBQ**, no canto superior esquerdo.

Todos os seus dados (bancos de questões, cabeçalho das provas e provas geradas) ficam na pasta de dados do EDM, mostrada no pé da página inicial (por padrão, Documentos/EDM). Ela fica fora da pasta do pacote: reinstalar ou atualizar o EDM não a apaga.

## Banco de questões › Criar banco

Este menu é destinado àqueles que ainda não têm um banco de questões e gostariam de começar a contribuir com suas questões. No cartão **Você e seu banco**, escolha seu país, coloque seu nome completo e uma sigla que representará seu banco. A sigla deve ter exatamente três letras maiúsculas, para que haja uma padronização. Caso sua sigla coincida com outra já existente, um alerta pedirá que você a troque.

No cartão **Primeira disciplina e assunto**, escolha uma _disciplina_ e um _assunto_ desta disciplina. Siga o exemplo sugerido.

Em seguida, clique no botão **Criar banco**. O aplicativo cria as pastas do banco e, ao fechar a mensagem, recarrega a página para que o novo banco já apareça.

## Banco de questões › Nova disciplina ou assunto

Neste menu você pode criar novas disciplinas ou novos assuntos de uma disciplina que já existe. Para um bom funcionamento do aplicativo, toda vez que criar uma disciplina, crie pelo menos um assunto para ela.

Escolha o país e o banco no cartão **Nova disciplina** e clique em **Criar disciplina**; para um assunto, escolha a disciplina no cartão **Novo assunto** e clique em **Criar assunto**. A página é recarregada em seguida, e a nova disciplina já aparece na lista de disciplinas.

Use letras minúsculas nos nomes de disciplinas e assuntos. Caso o nome seja composto, separe as palavras com *underline* (\_). Evite acentos e caracteres especiais.

## Banco de questões › Escrever questões

Depois de criar seu banco de questões, você já pode escrever sua primeira questão. Há duas formas, nas abas do topo da página:

1. **Assistente**
   * Para quem não conhece LaTeX. Escolha o tipo de questão nas abas (aberta - texto, aberta - numérica, única escolha, múltipla escolha, associação ou mista) e siga o exemplo sugerido. Enquanto faltar alguma informação, o botão **Salvar** fica desabilitado e o que falta aparece logo abaixo dele. Ao salvar, um arquivo "myfile.Rnw" é baixado para a pasta padrão do seu sistema (geralmente a pasta *Downloads*).

2. **Modelos em LaTeX**
   * Para quem tem algum conhecimento de LaTeX. Para cada tipo de questão é apresentado o código-fonte, que você pode editar na própria página e salvar com o botão **Salvar** (também como "myfile.Rnw").

Nos dois casos, renomeie o arquivo e copie-o para a pasta do assunto, dentro do seu banco (questionbank/*país*/*SIGLA*/*disciplina*/*assunto*/*tipo*/*nível*). Leia o texto em https://github.com/ivanalaman/questionbankEDM/tree/master/lang/portuguese_br para mais detalhes.

As questões devem seguir o padrão do pacote [exams](https://cran.r-project.org/package=exams). Embora o aplicativo tente minimizar o seu esforço, aconselhamos o site oficial do pacote, http://www.r-exams.org/, para um conhecimento mais profundo.

## Montar prova

Agora estamos prontos para utilizar o aplicativo.

No cartão **Cabeçalho da prova**, edite o cabeçalho da sua prova ou lista de exercícios. O que você digitar fica salvo para a próxima vez.

No cartão **Questões**, escolha quantas provas deseja gerar. Por exemplo, se há 10 alunos na turma, gere 10 provas, uma para cada aluno. Em seguida, marque o(s) banco(s) de questões e clique nas linhas das questões que farão parte da prova (a linha selecionada fica destacada). Para ver uma questão antes, clique no botão **Visualizar** da linha.

Por fim, escolha o formato:

* **Gerar PDF**: provas para imprimir (precisa de LaTeX instalado).
* **Gerar XML (Moodle)**: para importar no Moodle.
* **Prova offline (HTML)**: um arquivo HTML por versão, que o aluno faz no computador sem internet. As respostas ficam salvas no navegador enquanto são digitadas; ao concluir, o aluno vê a nota e recebe um código de verificação (texto, QR Code e arquivo .txt). O gabarito fica no arquivo *prova_gabarito_<número>.json*, que **não** deve ser enviado aos alunos.
* **Baixar questões (ZIP)**: os arquivos .Rnw das questões escolhidas.

Os arquivos gerados ficam na pasta *provas*, dentro da pasta de dados. Se alguma questão tiver problema, o aplicativo indica qual arquivo falhou, o erro e como resolver.

## Corrigir prova offline

Cole os códigos de verificação dos alunos (um por linha) ou carregue os arquivos .txt ou o CSV de um leitor de QR Code e clique em **Corrigir**. As notas são recalculadas com o gabarito da prova, que o aplicativo procura na pasta *provas* (se estiver em outra pasta, carregue o arquivo .json no próprio painel).

A tabela de notas aponta códigos inválidos, gabaritos que faltam, matrículas repetidas, notas diferentes das recalculadas e saídas da prova (troca de janela, minimizar, fechar e reabrir). Abaixo dela, cada resposta aparece questão por questão. Para dar nota às questões discursivas ou ajustar uma nota, dê um duplo clique na coluna **Nota do professor**. As notas e as respostas podem ser baixadas em CSV para o Excel.

## Banco de questões › Atualizar bancos (GitHub)

O grande objetivo do aplicativo é que você tenha um banco não só com suas questões, mas também com as de outros professores. Para atualizar seu banco com questões de outros professores, abra este menu e clique em **Atualizar**. É preciso internet.

No momento não há distinção de país, disciplina e assunto: a atualização baixa todos os arquivos que estão no servidor.

## Configurações

No menu **Configurações** (canto superior direito) você troca o **idioma** do aplicativo (a escolha fica gravada para a próxima vez), verifica se há uma versão nova em **Atualizar aplicativo**, recarrega a página ou fecha o aplicativo.

## Outras recomendações

Evite copiar a questão de outro banco para o seu, pois isso duplica as questões, e a ideia não é essa. Se houver algo errado numa questão de um banco que não é seu, envie um e-mail para o mantenedor do banco, que está no arquivo **CADASTRO.md** do repositório https://github.com/ivanalaman/questionbankEDM.

Faça como o autor do aplicativo: seja **solidário** e **compartilhe**. Depois de colocar algumas questões no seu banco, envie-o compactado para o e-mail iballaman@uesc.br. Após a revisão, seu banco será colocado no repositório https://github.com/ivanalaman/questionbankEDM, para que outros usuários também possam utilizar suas questões.

Caso encontre algum *bug* no aplicativo e não tenha intimidade suficiente com programação para corrigi-lo, envie um e-mail para iballaman@uesc.br relatando o *bug* para que possa ser corrigido.
