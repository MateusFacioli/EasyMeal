Sellers and buyers have this app to make deal


#ATALHOS 
cmd + option + enter = canva
CMD + SHIFT + L = ICONS
usando mvvm e core data e swiftui e principio solid
faça um ponto abaixo por  vez
- duplique as funcoes do databaseservice usando async/ await para comparar com o que ja existe
- centralize a responsabilidade do firebase para evitar erro de inicializacao duplicada
- crie um sistema de logging removendo os prints do projeto, podendo adicionar mais se necessário, alterando a mensagem e os icones se faz sentido, ou crie tagueamentos para o google analytics ou firebase
- tratamento de erros, evitando CRASHS E TELAS COM LOADING INFINITO, TELAS SEM ACOES ETC CRIE TELAS GENERICAS REAPROVEITADAS COM UM STATUSCODE INTERNO
- como resolver esses caminhos Firebase  strings soltas; constantes ou repositórios tipados.
- funcoes faltantes ainda irei desenvolver e assim irei remover o mock
- resolver e remover todos //MARK: TODO MATT 
- PERMITIR COLAR EM CAMPOS E FORMATAR DEPOIS DE COLAR,  SENHA NAO PERMITIR COPIAR
- No cadastro  do comerciante ter o tipo de alimento ou serviço, para popular o vetor, tais como lanches, bebidas, trufas, pizzas, marmitas, fits etc 
- Alterar ajustes para ser igual nativo notificações, localização, câmera etc removendo da configuração nativa  (ajustes -> app -> configurações desse app)

 
#VALIDAÇÕES E VERIFICAÇÕES
- cpf e cnpj (sem repeticao)
- endereço + cep
- logar com telefone(sms) 
- copiar e colar - menos senha
- quando ficar off o SellerDetailView nao está atualizando o status nem o mapa, nao permitir criar rota quando está off
- em constant enum //confirmados, retirados, pagos (pix - cartao - cash), cancelados etc
- ajuda e suporte (instagram ? bot ? Linkedin)
- sobre o EasyMeal -> politica de privacidade ? 
- notificações -> (permissoes remover do cel mesmo)
- por o qr code em orders tbm
- clicar em ver todos pedidos recentes -> redirecionar para aba pedidos
- em comerciante -> cardapio  deixar user criar uma categoria de alimentação ?
- por loading na chamada do sellerdetailview




#REMOVER CLIENTE
criar as viewcontroller remover funcoes e logica da view 
remover mocks
remover comentarios




#FEATURES COMUNS / FIREBASE / LOGIN / NOTIFICACOES / PERMISSOES
- tela home ok
- tela login
-> se errar email / senha está voltando para home sem aviso 

- tela esqueci a senha
-> padronizar cores e botoes (botao verde desativado e azul ativo, x para fechar do lado esquerdo icone azul)

- apos cadastro
-> logar

- notificações
- permissões camera / localizacao/ 
- vincular com google agenda ? ou calendario nativo ?
- editar e perfil ser igual

- padrão de cores ok
-> ifood padrao de cor (branco e cinza e ao selecionar preto preenchido com uma leve animacao) -> puxar cores do logo
-> por tudo preto e branco ou laranja e azul, as vezes volta com voltar e as vezes com setinha (acoes rapidas, filtros, status, perfil)
-> criar os icones em um arquivo só
 
$ 
-> monetizacao = plano de negocio sebrae de 8 a 10% por mes por pedido pesquisar concorrentess


#FEATURES - COMERCIANTES
- padronizar -> ações rápidas / configurações

- botão ver todos para pedidos 
-> remover / por função (dashboard)

- horários de hoje -> ver todos 
-> botão de mapa e adicionar não fica claro o que é,
-> na listagem ou por apelido que user digitou ou por endereço completo não deixar em branco

- ações rápidas

- cardapio 
-> está subindo foto? 
-> (tem botão cancelar e salvar -> mudar para fechar?) 

- agenda 
-> tem botão fechar do lado esquerdo

- localização 
-> tem botão x para fechar  do lado direito

- pedidos
 -> não tem botão sair / fechar (é diferente do menu pois não tem o toolbar)
 -> reavaliar status
 -> remover o status preparando alterar para (entregue/ retirado, pendente retirada, devolvido/ troca, confirmado) ?
 -> remover mock
 
- finanças / financeiro 
-> nomes diferentes em botão e em menu
-> não tem botão sair / fechar (é diferente do menu pois não tem o toolbar)
-> contas por localização qual ponto rende mais e em qual horario vende mais
-> implementar todas as funções compra, venda, lucro, entregues, devolvidos, estoques
-> pagamentos recebidos por pix + cartao etc

- clientes 
-> implementar visualizar avaliações de estrelas e ou comentários, 
-> quantos clientes me favoritaram -> desconto tratativa diferente etc

- estoque 
-> implementar (um contador de pedidos / automatico / entregas)?

- receber 
-> tirar mock e rever
-> tem botão x para fechar  do lado direito

- configurações
 -> subir foto
 -> online e offline reduntante 
 -> estatísticas faz sentido ?
 -> informações do negócio repaginar
 -> editar o perfil  (verificar) -> alterar para minhas preferencias
 -> notificações/ configurações -> implementar (verificar permissões adicionar e remover do app)
        -> ao entrar está com titulo configurações
        -> politica de privacidade -> implementar (ter nos 2)
        -> termos de uso -> implementar (ter nos 2)
        -> limpar cache -> implementar verificar se vale
        -> exportar dados -> implementar verificar se vale
 -> pagamentos -> implementar(adicionar conta  validar com terceiros)
 ->  ajuda e suporte -> implementar
 -> revalidar o excluir conta (nao remove auth, mas remove todo o resto) 
 
 
 #FEATURES CLIENTE
 - home
 -> cores do filtro e dos botões dos menus inferiores(é diferente para cada perfil ? preto e vermelho), icones
toolbar feitas

- favoritos
-> implementar /testar
-> (salvar os favoritos, adicionar e remover sem confirmação)
-> botao azul explorar vendedores  abrir tela de descobrir 

- pedidos
-> cores e barra de progresso todo selecionado será laranja degrade
-> status organizar / alterar
-> em alguns status está demorando para abrir por loading (entregue) -> avaliar compra laranja
-> em alguns status o botão azul ver localização está sem ação
-> remover mock
-> botão fechar lado direito
-> botao no filtro cancelar -> fazer pedido não faz sentido
-> verificar barra de status (preparando nao terá) acho que é a visao do comerciante (pedido -> concluido/entregue), data e valor, nome local, id, item
-> avaliar -> detalhe mostrar o mapa ao clicar para ver localizacao)

- perfil
-> Subir foto e validar tamanho (por icone de foto dentro do editar ?)
-> por um nome no grupo de estatísticas (pedidos, favoritos, avaliações)
-> informações pessoais
    -> mascara em telefone está errada / por mascara
-> preferencias
    -> raio de busca -> implementar remover o >
    -> notificações -> implementar remover o > 
    -> pagamento -> implementar remover o > tipos por cartão / validar com empresas terceiras etc
-> pedidos recentes 
    -> botao ver todos -> implementar
    
- conta

- editar perfil ->  alterar para minhas preferencias
    -> preferencias (editar para 1.5km filtro ja esta funcionando
    -> (pedidos mudar para compras ?) 
    -> notificações implementar
    ->formas de pagamentos -> pix (gerar/ ler qr-code), credito, débito  ao selecionar abrir o campo para inserir dados / pedir camera
    ->filtrar o comerciante pelo tipo de refeicao ou ser dinamico a listagem
    -> como filtrar os tipo de notificacoes
    -> tem botões cancelar na esquerda e salvar na direita
    
- configurações
    -> remover modo escuro / som / vibracao/  limpar cache, exportar meus dados
    -> só implementar politica de privacidade e termos de uso  e a versão será na tela anterior
    -> tem botão concluir do lado direito
 
 
 
#NOVAS FEATURES COMERCIANTE 
 - modo praia
 -> cores e icones
 -> "scan da praia" -> localização / inserir o nome da praia etc
 
 
#FEATURE NOVA EMPRESAS
- ESTILO IFOOD PARA GRANDES COMERCIANTES MAIS ACESSIVEL COM TAXA REDUZIDA PARA ENTREGADORES E RESTAURANTES

- SKOVA AT HOME/ HOME ESCOVA app para cabelos em transicao / chapinha escova a domicilio/ TINTURA,  profissionais cuidadosos bem equipados usam as coisas  SEM CORTE TICKET MEDIO DE 190-200 COBRAR POR HORA COBRAR POR SERVIÇO COBRAR 120 10% DESLOCAMANETO DINAMICO 1 REAL O KM ACIMA DE 25KM POR EXEMPLO OU FILTRAR POR BAIRRO (GET NINJA) PARECIDO COM A VAN DE PET
