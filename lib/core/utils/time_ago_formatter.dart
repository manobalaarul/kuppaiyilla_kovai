class TimeAgoFormatter {
  static String format(DateTime dt, {bool isTamil = false}) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) {
      return isTamil ? 'சற்று முன்' : 'Just now';
    } else if (diff.inMinutes < 60) {
      return isTamil
          ? '${diff.inMinutes} நிமிடம் முன்'
          : '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return isTamil ? '${diff.inHours} மணிநேரம் முன்' : '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return isTamil ? '${diff.inDays} நாள் முன்' : '${diff.inDays}d ago';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }
}
