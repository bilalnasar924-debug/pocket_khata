class SettingsModel {
  final int? id;
  final int openingBalance;
  final String currency;
  SettingsModel({
    this.id,
    required this.openingBalance,
    required this.currency,
  });
  Map<String,dynamic> toMap(){
    return{
      'opening_balance' : openingBalance,
      'currency' : currency,
    };
  }
  factory SettingsModel.fromMap(Map<String, dynamic> map){
    return SettingsModel(
      id: map['id'],
      openingBalance: map['opening_balance'],
      currency: map['currency'],
    );
  }
}