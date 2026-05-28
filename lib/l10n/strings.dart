enum AppLang { en, id }

class Strings {
  final AppLang lang;
  Strings(this.lang);

  bool get _en => lang == AppLang.en;

  String get appTitle => 'Sudoku No Ads';
  String get tagline => _en ? 'Free  ·  No Ads  ·  Forever' : 'Gratis  ·  Tanpa Iklan  ·  Selamanya';
  String get challengeBadge => '365 Days App Challenge · Day 4';
  String get createdBy => 'Created by: Ir. Riovan Styx Roring';

  String get selectLanguage => _en ? 'Select Language' : 'Pilih Bahasa';
  String get english => 'English';
  String get bahasa => 'Indonesia';
  String get continueBtn => _en ? 'Continue' : 'Lanjut';

  String get newGame => _en ? 'New Game' : 'Permainan Baru';
  String get newGameSub => _en ? 'Start the next level' : 'Mulai level berikutnya';
  String get continueGame => _en ? 'Continue' : 'Lanjutkan';
  String get continueSub => _en ? 'Resume your saved puzzle' : 'Lanjutkan puzzle tersimpan';
  String get noSaved => _en ? 'No saved puzzle' : 'Tidak ada puzzle tersimpan';
  String get custom => _en ? 'Custom' : 'Kustom';
  String get customSub => _en ? 'Pick any level you like' : 'Pilih level sesukamu';

  String get jumpTo => _en ? 'Jump to level' : 'Pergi ke level';
  String get randomLevel => _en ? 'Random Level' : 'Level Acak';
  String get recent => _en ? 'Recent Levels' : 'Level Terbaru';
  String get bestTimes => _en ? 'Best time' : 'Waktu terbaik';
  String get settings => _en ? 'Settings' : 'Pengaturan';
  String get playerName => _en ? 'Player name' : 'Nama pemain';
  String get autoCheck => _en ? 'Auto-check mistakes' : 'Cek otomatis kesalahan';
  String get mistakeLimit => _en ? 'Mistake limit' : 'Batas kesalahan';
  String get noLimit => _en ? 'No limit' : 'Tanpa batas';
  String get notes => _en ? 'Notes' : 'Catatan';
  String get undo => _en ? 'Undo' : 'Batal';
  String get erase => _en ? 'Erase' : 'Hapus';
  String get giveUp => _en ? 'Give up' : 'Menyerah';
  String get giveUpConfirm => _en ? 'Reveal the solution and end this puzzle?' : 'Tampilkan solusi dan akhiri puzzle ini?';
  String get reveal => _en ? 'Reveal' : 'Tampilkan';
  String get cancel => _en ? 'Cancel' : 'Batal';
  String get solved => _en ? 'Solved!' : 'Selesai!';
  String get newBest => _en ? 'New best time!' : 'Waktu terbaik baru!';
  String get leaderboard => _en ? 'Leaderboard' : 'Papan Peringkat';
  String get offline => _en ? 'Offline — local best only' : 'Luring — hanya waktu lokal';
  String get next => _en ? 'Next level' : 'Level berikutnya';
  String get back => _en ? 'Back' : 'Kembali';
  String get level => _en ? 'Level' : 'Level';
  String get time => _en ? 'Time' : 'Waktu';
  String get mistakes => _en ? 'Mistakes' : 'Kesalahan';
  String get noBest => _en ? 'No best time yet' : 'Belum ada waktu terbaik';
  String get gameOver => _en ? 'Out of mistakes' : 'Kesalahan habis';
  String get tryAgain => _en ? 'Try again' : 'Coba lagi';
  String get noRecent => _en ? 'No recent levels yet.' : 'Belum ada level terbaru.';
  String get inputName => _en ? 'Enter player name' : 'Masukkan nama pemain';
  String get save => _en ? 'Save' : 'Simpan';
  String get start => _en ? 'Start' : 'Mulai';
  String get loadingBoard => _en ? 'Generating puzzle…' : 'Membuat puzzle…';
  String get noLeaderboard => _en ? 'No scores yet for this level.' : 'Belum ada skor untuk level ini.';
  String get yourTime => _en ? 'Your time' : 'Waktu kamu';
  String get clueCount => _en ? 'Clues' : 'Petunjuk';
  String get size => _en ? 'Size' : 'Ukuran';
  String get language => _en ? 'Language' : 'Bahasa';
  String get preview => _en ? 'Preview' : 'Pratinjau';
  String get difficulty => _en ? 'Difficulty' : 'Tingkat kesulitan';
  String get beginner => _en ? 'Beginner' : 'Pemula';
  String get standard => _en ? 'Standard' : 'Standar';
  String get expert => _en ? 'Expert' : 'Ahli';
}
