// ブラウザ以外ではローカル保存を利用できません。
String? readRecords() => null;

void writeRecords(String records) {
  throw UnsupportedError('ブラウザで開いてください');
}
