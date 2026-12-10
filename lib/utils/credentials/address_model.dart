class Address {
    // Private fields
    String _addressTag = "";//: "--------------",
    String _address1 = "";
    String _address2 = "";
    String _city = "";
    String _state = "";
    String _zipCode = "";
    String _country = "";

    // Constructor
    Address(this._addressTag ,this._address1,this._address2 ,this._city,this._state, this._zipCode, this._country);

    // Getter for _addressTag
    String get addressTag => _addressTag;

    // Setter for _addressTag
    set addressTag(String value) {
      _addressTag = value;
    }
// Getter for _zipCode
    String get zipCode => _zipCode;

    // Setter for _zipCode
    set zipCode(String value) {
      _zipCode = value;
    }

    // Getter for _address1
    String get address1 => _address1;

    // Setter for _address1
    set address1(String value) {
      _address1 = value;
    }
  // Getter for _address2
    String get address2 => _address2;

    // Setter for _address2
    set address2(String value) {
      _address2 = value;
    }

// Getter for _state
    String get state => _state;

    // Setter for _state
    set state(String value) {
      _state = value;
    }

    // Getter for _city
    String get city => _city;

    // Setter for _city
    set city(String value) {
      _city = value;
    }
  // Getter for _country
    String get country => _country;

    // Setter for _country
    set country(String value) {
      _country = value;
    }
  Map<String, dynamic> toJson() => {
          'addressTag':_addressTag,
          'address1': _address1,
          'address2': _address2,
          'city': _city,
          'state': _state,
          'zipCode': _zipCode,
          'country' : _country 
        };

  // Create Address from JSON
  factory Address.fromJson(Map<String, dynamic> json) {
      return Address(
        json['addressTag'] as String,
        json['address1'] as String,
        json['address2'] as String,
        json['city'] as String,
        json['state'] as String,
        json['zipCode'] as String,
        json['country'] as String        
      );
    }

}