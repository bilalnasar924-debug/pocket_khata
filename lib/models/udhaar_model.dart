class UdhaarModel {
  final int? id;
  final String personName;
  final String type;
  final int amount;
  final String date;
  final String? description;
  final bool isSettled;
  UdhaarModel({
    this.id,
    required this.personName,
    required this.type,
    required this.amount,
    required this.date,
    this.description,
    this.isSettled = false,
  });

  Map<String,dynamic> toMap(){
    return{
      'person_name' : personName,
      'type' : type,
      'amount' : amount,
      'date' : date,
      'description' : description,
      'is_settled' : isSettled ? 1 : 0,
    };
  }
  factory UdhaarModel.fromMap(Map<String, dynamic> map){
    return UdhaarModel(
      id: map['id'],
      personName: map['person_name'],
      type: map['type'],
      amount: map['amount'],
      date: map['date'],
      description: map['description'],
      isSettled: map['is_settled'] == 1,
    );
  }
}