import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MemoriaApp());

// ===========================================================================
// CORES RADIOATIVAS
// ===========================================================================
const Color kVerdeNeon = Color(0xFF39FF14);
const Color kMagenta = Color(0xFFFF00E5);
const Color kCiano = Color(0xFF00F0FF);
const Color kAmarelo = Color(0xFFFFEA00);
const Color kLaranja = Color(0xFFFF6A00);
const Color kFundo = Color(0xFF050510);
const Color kPainel = Color(0xFF0B0B1E);

// ===========================================================================
// MODELOS
// ===========================================================================
class Personagem {
  const Personagem(this.nome, this.atitude, this.emoji, this.cor);

  final String nome;
  final String atitude;
  final String emoji;
  final Color cor;
}

/// Edite aqui para personalizar nomes, atitudes, emojis e cores das peças.
/// Cada personagem vira 2 cartas no tabuleiro (20 cartas no total).
const List<Personagem> personagens = [
  Personagem('Bily', 'Calmo até no deploy de sexta', '😎', kCiano),
  Personagem('Zanona', 'Caçador de bugs profissional', '🕵️', kMagenta),
  Personagem('Sarovisck', 'Gênio dos algoritmos', '🧠', kVerdeNeon),
  Personagem('Amanda', 'Rainha do front-end', '🎨', kAmarelo),
  Personagem('Wenda', 'Lança código sem medo', '🚀', kLaranja),
  Personagem('Chiq', 'Movido a café e commits', '☕', kCiano),
  Personagem('Tanajura', 'Trabalha em equipe como formiga', '🐜', kVerdeNeon),
  Personagem('YuRy', 'Gamer oficial da turma', '🎮', kMagenta),
  Personagem('Lildask', 'Compila sob pressão', '🔥', kLaranja),
  Personagem('QuemÉDezesseTI', 'O mistério do código', '🤖', kAmarelo),
];

class Carta {
  Carta(this.id, this.personagem);

  final int id;
  final Personagem personagem;
  bool virada = false;
  bool combinada = false;
}

// ===========================================================================
// APP
// ===========================================================================
class MemoriaApp extends StatelessWidget {
  const MemoriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memória Radioativa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kFundo,
        useMaterial3: true,
      ),
      home: const JogoPage(),
    );
  }
}

// ===========================================================================
// TELA DO JOGO (lógica + layout)
// ===========================================================================
class JogoPage extends StatefulWidget {
  const JogoPage({super.key});

  @override
  State<JogoPage> createState() => _JogoPageState();
}

class _JogoPageState extends State<JogoPage>
    with SingleTickerProviderStateMixin {
  late List<Carta> _cartas;
  late final AnimationController _fundoCtrl;

  int? _primeira;
  bool _bloqueado = false;
  int _jogadas = 0;
  int _pares = 0;
  int _segundos = 0;
  int? _recorde;
  int _partida = 0;
  Timer? _timer;
  Personagem? _ultima;

  @override
  void initState() {
    super.initState();
    _fundoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _embaralhar();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fundoCtrl.dispose();
    super.dispose();
  }

  /// Cria os 20 cartões (2 de cada personagem) e embaralha a cada rodada.
  void _embaralhar() {
    _timer?.cancel();
    final lista = <Carta>[];
    var id = 0;
    for (final p in personagens) {
      lista.add(Carta(id++, p));
      lista.add(Carta(id++, p));
    }
    lista.shuffle(Random());
    _cartas = lista;
    _primeira = null;
    _bloqueado = false;
    _jogadas = 0;
    _pares = 0;
    _segundos = 0;
    _ultima = null;
    _partida++;
  }

  void _novoJogo() => setState(_embaralhar);

  void _iniciarTempo() {
    if (_timer != null && _timer!.isActive) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _segundos++);
    });
  }

  void _tocar(int i) {
    if (_bloqueado) return;
    final carta = _cartas[i];
    if (carta.virada || carta.combinada) return;

    HapticFeedback.selectionClick();
    _iniciarTempo();
    setState(() {
      carta.virada = true;
      _ultima = carta.personagem;
    });

    if (_primeira == null) {
      _primeira = i;
      return;
    }

    final a = _cartas[_primeira!];
    final b = carta;
    _primeira = null;
    setState(() => _jogadas++);

    if (a.personagem.nome == b.personagem.nome) {
      HapticFeedback.mediumImpact();
      setState(() {
        a.combinada = true;
        b.combinada = true;
        _pares++;
      });
      if (_pares == personagens.length) _vitoria();
    } else {
      _bloqueado = true;
      final partidaAtual = _partida;
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted || partidaAtual != _partida) return;
        setState(() {
          a.virada = false;
          b.virada = false;
          _bloqueado = false;
        });
      });
    }
  }

  void _vitoria() {
    _timer?.cancel();
    if (_recorde == null || _jogadas < _recorde!) _recorde = _jogadas;
    final partidaAtual = _partida;
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted || partidaAtual != _partida) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => DialogoVitoria(
          jogadas: _jogadas,
          tempo: _formatar(_segundos),
          onJogarNovamente: () {
            Navigator.of(ctx).pop();
            _novoJogo();
          },
        ),
      );
    });
  }

  String _formatar(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _fundoCtrl,
        builder: (context, child) {
          final t = _fundoCtrl.value;
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1 + t, -1),
                end: Alignment(1 - t, 1),
                colors: const [
                  Color(0xFF050510),
                  Color(0xFF14003D),
                  Color(0xFF002B1A),
                  Color(0xFF050510),
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              children: [
                _cabecalho(),
                const SizedBox(height: 10),
                _estatisticas(),
                const SizedBox(height: 10),
                Expanded(child: _tabuleiro()),
                const SizedBox(height: 10),
                _faixaAtitude(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return Row(
      children: [
        Expanded(
          child: ShaderMask(
            shaderCallback: (rect) => const LinearGradient(
              colors: [kVerdeNeon, kCiano, kMagenta],
            ).createShader(rect),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '☢ MEMÓRIA RADIOATIVA',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: Colors.white,
                  shadows: [Shadow(color: kVerdeNeon, blurRadius: 18)],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Reiniciar e embaralhar',
          onPressed: _novoJogo,
          icon: const Icon(Icons.refresh_rounded, color: kAmarelo, size: 30),
        ),
      ],
    );
  }

  Widget _estatisticas() {
    return Row(
      children: [
        Expanded(child: Estatistica('JOGADAS', '$_jogadas', kCiano)),
        const SizedBox(width: 8),
        Expanded(child: Estatistica('TEMPO', _formatar(_segundos), kMagenta)),
        const SizedBox(width: 8),
        Expanded(
          child: Estatistica(
            'PARES',
            '$_pares/${personagens.length}',
            kVerdeNeon,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Estatistica('RECORDE', _recorde?.toString() ?? '-', kAmarelo),
        ),
      ],
    );
  }

  Widget _tabuleiro() {
    return LayoutBuilder(
      builder: (context, c) {
        const espaco = 10.0;
        final colunas = c.maxWidth > 900 ? 5 : 4;
        final linhas = (_cartas.length / colunas).ceil();
        final largura = (c.maxWidth - espaco * (colunas - 1)) / colunas;
        final altura = (c.maxHeight - espaco * (linhas - 1)) / linhas;
        final proporcao =
            altura > 0 ? (largura / altura).clamp(0.5, 1.6).toDouble() : 1.0;

        return GridView.builder(
          itemCount: _cartas.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: colunas,
            mainAxisSpacing: espaco,
            crossAxisSpacing: espaco,
            childAspectRatio: proporcao,
          ),
          itemBuilder: (context, i) => CartaWidget(
            carta: _cartas[i],
            onTap: () => _tocar(i),
          ),
        );
      },
    );
  }

  Widget _faixaAtitude() {
    final p = _ultima;
    final cor = p?.cor ?? kVerdeNeon;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(p?.nome ?? 'vazio'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: kPainel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cor, width: 1.6),
          boxShadow: [BoxShadow(color: cor.withAlpha(110), blurRadius: 14)],
        ),
        child: Text(
          p == null
              ? 'Vire uma peça para descobrir a atitude do personagem!'
              : '${p.emoji}  ${p.nome}: ${p.atitude}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: cor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// WIDGETS
// ===========================================================================
class Estatistica extends StatelessWidget {
  const Estatistica(this.titulo, this.valor, this.cor, {super.key});

  final String titulo;
  final String valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: kPainel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cor, width: 1.4),
        boxShadow: [BoxShadow(color: cor.withAlpha(90), blurRadius: 10)],
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              titulo,
              style: TextStyle(
                color: cor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CartaWidget extends StatelessWidget {
  const CartaWidget({super.key, required this.carta, required this.onTap});

  final Carta carta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mostrar = carta.virada || carta.combinada;

    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: mostrar ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        builder: (context, v, _) {
          final frente = v > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(v * pi),
            child: frente
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(pi),
                    child: _frente(),
                  )
                : _verso(),
          );
        },
      ),
    );
  }

  Widget _verso() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0050), Color(0xFF003D2A)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kCiano, width: 2),
        boxShadow: [BoxShadow(color: kCiano.withAlpha(110), blurRadius: 10)],
      ),
      child: const Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.all(6),
            child: Text(
              '☢',
              style: TextStyle(
                fontSize: 38,
                color: kVerdeNeon,
                shadows: [Shadow(color: kVerdeNeon, blurRadius: 16)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _frente() {
    final p = carta.personagem;
    final cor = carta.combinada ? kVerdeNeon : p.cor;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: kPainel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cor, width: carta.combinada ? 3 : 2),
        boxShadow: [
          BoxShadow(
            color: cor.withAlpha(carta.combinada ? 170 : 110),
            blurRadius: carta.combinada ? 20 : 10,
            spreadRadius: carta.combinada ? 2 : 0,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(p.emoji, style: const TextStyle(fontSize: 40)),
            ),
          ),
          Expanded(
            flex: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                p.nome,
                style: TextStyle(
                  color: cor,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  shadows: [Shadow(color: cor, blurRadius: 8)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DialogoVitoria extends StatelessWidget {
  const DialogoVitoria({
    super.key,
    required this.jogadas,
    required this.tempo,
    required this.onJogarNovamente,
  });

  final int jogadas;
  final String tempo;
  final VoidCallback onJogarNovamente;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: kPainel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: kVerdeNeon, width: 2.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 8),
            ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                colors: [kVerdeNeon, kCiano, kMagenta],
              ).createShader(rect),
              child: const Text(
                'VOCÊ VENCEU!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Você achou todos os pares em $jogadas jogadas\nno tempo de $tempo.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onJogarNovamente,
              icon: const Icon(Icons.replay_rounded),
              label: const Text(
                'JOGAR NOVAMENTE',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kVerdeNeon,
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 12,
                shadowColor: kVerdeNeon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
