class RepaymentModel {
  final int? id;
  final int udhaarId;
  final int amount;
  final String date;
  final String? description;
  RepaymentModel({
    this.id,
    required this.udhaarId,
    required this.amount,
    required this.date,
    this.description,
  });
  Map<String, dynamic> toMap() {
    return {
      'udhaar_id': udhaarId,
      'amount': amount,
      'date': date,
      'description': description,
    };
  }

  factory RepaymentModel.fromMap(Map<String, dynamic> map) {
    return RepaymentModel(
      id: map['id'],
      udhaarId: map['udhaar_id'],
      amount: map['amount'],
      date: map['date'],
      description: map['description'],
    );
  }
}
