/// Bloque les messages qui poussent à continuer la conversation hors de la
/// plateforme (numéros, emails, liens, réseaux sociaux...).
class MessageGuard {
  static const String warning =
      'Message non envoyé : pour ta sécurité, les échanges (numéro, email, lien, '
      'réseaux sociaux) doivent rester dans l\'application. '
      'Les paiements hors plateforme ne sont pas protégés.';

  static final _phoneRun = RegExp(r'\+?\d[\d\s.\-()]{6,}\d');
  static final _email = RegExp(r'[a-z0-9._%+\-]+\s?(@|\(at\)|\[at\])\s?[a-z0-9.\-]+\.[a-z]{2,}');
  static final _link = RegExp(r'(https?://|www\.|\bwa\.me|\bt\.me|\.com\b|\.be\b|\.cd\b|\.fr\b)');
  static final _apps = RegExp(
      r'(whats\s?app|watsap|wassap|telegram|snap(chat)?\b|insta(gram)?\b|facebook|messenger|tiktok|\bsignal\b|viber|wechat|\bimo\b)');
  static final _handle = RegExp(r'(^|\s)@\w{3,}');
  static final _phrases = RegExp(
      r'(hors (de )?(l.?)?(app|appli|application|site|plateforme)|en priv[eé]\b|(mon|ton|votre) (num[eé]ro|n°|tel|t[eé]l[eé]phone|e-?mail|mail)|(contacte|appelle|[eé]cris)[- ]moi (sur|au|en))');

  static final _spelledNumber = RegExp(
      r'((z[eé]ro|un|deux|trois|quatre|cinq|six|sept|huit|neuf)[\s,.\-]+){5,}(z[eé]ro|un|deux|trois|quatre|cinq|six|sept|huit|neuf)');

  static bool isBlocked(String text) {
    final t = text.toLowerCase();
    for (final m in _phoneRun.allMatches(t)) {
      final digits = m.group(0)!.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length >= 8) return true;
    }
    // Numéro caché au milieu de lettres ou de symboles (ex. « 049 g 56 3 #99 #02 »).
    if (t.replaceAll(RegExp(r'[^0-9]'), '').length >= 8) return true;
    // Numéro écrit en toutes lettres (« zéro quatre neuf ... »).
    if (_spelledNumber.hasMatch(t)) return true;
    return _email.hasMatch(t) ||
        _link.hasMatch(t) ||
        _apps.hasMatch(t) ||
        _handle.hasMatch(t) ||
        _phrases.hasMatch(t);
  }
}

class BlockedMessageException implements Exception {
  @override
  String toString() => MessageGuard.warning;
}
