enum AppLang { en, id }

class Strings {
  final AppLang lang;
  Strings(this.lang);

  String get appTitle => 'Sudoku No Ads';
  String get challengeBadge => '365 Days App Challenge · Day 4';
  String get createdBy => 'Created by: Ir. Riovan Styx Roring';

  String get pickLanguage => lang == AppLang.en ? 'Choose your language' : 'Pilih bahasa Anda';
  String get english => 'English';
  String get bahasa => 'Bahasa Indonesia';
  String get continueBtn => lang == AppLang.en ? 'Continue' : 'Lanjutkan';
  String get newGame => lang == AppLang.en ? 'New Game' : 'Permainan Baru';
  String get levelPicker => lang == AppLang.en ? 'Level' : 'Level';
  String get jumpTo => lang == AppLang.en ? 'Jump to level' : 'Pergi ke level';
  String get randomLevel => lang == AppLang.en ? 'Random Level' : 'Level Acak';
  String get recent => lang == AppLang.en ? 'Recent Levels' : 'Level Terbaru';
  String get bestTimes => lang == AppLang.en ? 'Best Times' : 'Waktu Terbaik';
  String get settings => lang == AppLang.en ? 'Settings' : 'Pengaturan';
  String get playerName => lang == AppLang.en ? 'Player name' : 'Nama pemain';
  String get autoCheck => lang == AppLang.en ? 'Auto-check mistakes' : 'Cek otomatis kesalahan';
  String get mistakeLimit => lang == AppLang.en ? 'Mistake limit' : 'Batas kesalahan';
  String get noLimit => lang == AppLang.en ? 'No limit' : 'Tanpa batas';
  String get notes => lang == AppLang.en ? 'Notes' : 'Catatan';
  String get undo => lang == AppLang.en ? 'Undo' : 'Batal';
  String get erase => lang == AppLang.en ? 'Erase' : 'Hapus';
  String get giveUp => lang == AppLang.en ? 'Give up' : 'Menyerah';
  String get giveUpConfirm => lang == AppLang.en ? 'Reveal the solution and end this puzzle?' : 'Tampilkan solusi dan akhiri puzzle ini?';
  String get reveal => lang == AppLang.en ? 'Reveal' : 'Tampilkan';
  String get cancel => lang == AppLang.en ? 'Cancel' : 'Batal';
  String get solved => lang == AppLang.en ? 'Solved!' : 'Selesai!';
  String get newBest => lang == AppLang.en ? 'New best time!' : 'Waktu terbaik baru!';
  String get leaderboard => lang == AppLang.en ? 'Leaderboard' : 'Papan Peringkat';
  String get offline => lang == AppLang.en ? 'Offline — local best only' : 'Luring — hanya waktu lokal';
  String get next => lang == AppLang.en ? 'Next level' : 'Level berikutnya';
  String get back => lang == AppLang.en ? 'Back' : 'Kembali';
  String get level => lang == AppLang.en ? 'Level' : 'Level';
  String get time => lang == AppLang.en ? 'Time' : 'Waktu';
  String get mistakes => lang == AppLang.en ? 'Mistakes' : 'Kesalahan';
  String get noBest => lang == AppLang.en ? 'No best time yet' : 'Belum ada waktu terbaik';
  String get gameOver => lang == AppLang.en ? 'Out of mistakes' : 'Kesalahan habis';
  String get tryAgain => lang == AppLang.en ? 'Try again' : 'Coba lagi';
  String get noRecent => lang == AppLang.en ? 'No recent levels — start with level 1.' : 'Belum ada level terbaru — mulai dari level 1.';
  String get inputName => lang == AppLang.en ? 'Enter player name' : 'Masukkan nama pemain';
  String get save => lang == AppLang.en ? 'Save' : 'Simpan';
  String get follow => lang == AppLang.en ? 'Follow the creator' : 'Ikuti kreator';
  String get start => lang == AppLang.en ? 'Start' : 'Mulai';
  String get loadingBoard => lang == AppLang.en ? 'Generating puzzle…' : 'Membuat puzzle…';
  String get noLeaderboard => lang == AppLang.en ? 'No scores yet for this level.' : 'Belum ada skor untuk level ini.';
  String get yourTime => lang == AppLang.en ? 'Your time' : 'Waktu kamu';
  String get clueCount => lang == AppLang.en ? 'Clues' : 'Petunjuk';
  String get size => lang == AppLang.en ? 'Size' : 'Ukuran';
}
