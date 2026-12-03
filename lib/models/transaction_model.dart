class TransactionModel {
  final int? id;
  final String type;
  final int categoryId;
  final int amount;
  final String? description;
  final String date;
  TransactionModel({
    this.id,
    required this.type,
    required this.categoryId,
    required this.amount,
    this.description,
    required this.date,
  });
  Map<String,dynamic> toMap(){
    return{
      'type' : type,
      'category_id' : categoryId,
      'amount' : amount,
      'description' : description,
      'date' : date,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map){
    return TransactionModel(
      id: map['id'],
      type: map['type'],
      categoryId: map['category_id'],
      amount: map['amount'],
      description: map['description'],
      date: map['date'],
    );
  }
}