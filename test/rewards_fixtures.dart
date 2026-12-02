import 'package:pharmacash_mobile/models/money.dart';

// JSON as the server sends it (app/schemas/wallet.py, customer.py).

const Map<String, dynamic> branchRef = <String, dynamic>{
  'id': 'b-raj',
  'code': 'RAJ-CB',
  'name': 'Raj Pharma',
  'area': 'Cowl Bazar',
};

const Map<String, dynamic> staffRef = <String, dynamic>{
  'id': 'u-1',
  'full_name': 'Lakshmi Devi',
  'role': 'staff',
};

Map<String, dynamic> customerSummaryJson({
  int available = 12000,
  int pending = 5000,
  bool activated = true,
  String? name = 'Ravi Kumar',
}) => <String, dynamic>{
  'id': 'c-1',
  'full_name': name,
  'phone': '+919900112233',
  'phone_masked': '+91 ••••• •2233',
  'activated': activated,
  'has_pin': true,
  'available_paise': available,
  'pending_paise': pending,
  'next_available_at': '2030-01-02T10:00:00Z',
  'expiring_soon_paise': 0,
  'expiring_soon_at': null,
};

Map<String, dynamic> creditJson({int amount = 5000}) => <String, dynamic>{
  'id': 'cr-1',
  'amount_paise': amount,
  'remaining_paise': amount,
  'created_at': '2026-12-01T10:00:00Z',
  'available_at': '2030-01-02T10:00:00Z',
  'expires_at': '2026-12-31T10:00:00Z',
  'cancelled_at': null,
  'branch': branchRef,
  'given_by': staffRef,
};

Map<String, dynamic> myWalletJson({int balance = 150000}) => <String, dynamic>{
  'balance_paise': balance,
  'max_give_paise': 50000,
  'hold_hours': 24,
  'expiry_days': 30,
  'recent': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'l-1',
      'kind': 'give',
      'amount_paise': 5000,
      'created_at': '2026-12-01T09:00:00Z',
      'actor': staffRef,
      'staff': staffRef,
      'staff_balance_after': balance,
      'customer': <String, dynamic>{
        'id': 'c-1',
        'full_name': 'Ravi Kumar',
        'phone_masked': '+91 ••••• •2233',
      },
      'branch': branchRef,
      'lot_id': 'cr-1',
      'redemption_id': null,
      'note': null,
      'cancellable': true,
    },
  ],
};

Map<String, dynamic> redemptionJson({int amount = 2000, int left = 10000}) =>
    <String, dynamic>{
      'id': 'r-1',
      'amount_paise': amount,
      'method': 'qr',
      'created_at': '2026-12-01T11:00:00Z',
      'branch': branchRef,
      'staff': staffRef,
      'customer': customerSummaryJson(available: left),
      'reversed_at': null,
    };

Map<String, dynamic> customerMeJson({int available = 12000}) =>
    <String, dynamic>{
      'customer': <String, dynamic>{
        'id': 'c-1',
        'phone': '+919900112233',
        'full_name': 'Ravi Kumar',
        'locale': 'en',
        'has_pin': true,
        'activated_at': '2026-11-20T10:00:00Z',
      },
      'wallet': <String, dynamic>{
        'available_paise': available,
        'pending_paise': 5000,
        'next_available_at': '2030-01-02T10:00:00Z',
        'expiring_soon_paise': 0,
        'expiring_soon_at': null,
        'lots': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'lot-1',
            'amount_paise': 12000,
            'remaining_paise': 12000,
            'status': 'available',
            'available_at': '2026-11-25T10:00:00Z',
            'expires_at': '2026-12-25T10:00:00Z',
            'branch_name': 'Raj Pharma',
          },
        ],
        'activity': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'a-1',
            'kind': 'received',
            'amount_paise': 12000,
            'at': '2026-11-24T10:00:00Z',
            'branch_name': 'Raj Pharma',
          },
        ],
      },
    };

Map<String, dynamic> customerTokensJson(int generation) => <String, dynamic>{
  ...customerMeJson(),
  'access_token': 'c-access-$generation',
  'token_type': 'bearer',
  'expires_in': 900,
  'refresh_token': 'c-refresh-$generation',
};

// Model instances for fake repositories.

CustomerSummary customerSummary({int available = 12000}) =>
    CustomerSummary.fromJson(customerSummaryJson(available: available));

GiveResult giveResult({int amount = 5000, int balance = 145000}) =>
    GiveResult.fromJson(<String, dynamic>{
      'credit': creditJson(amount: amount),
      'customer': customerSummaryJson(activated: false),
      'staff_balance_paise': balance,
    });

Redemption redemption({int amount = 2000, int left = 10000}) =>
    Redemption.fromJson(redemptionJson(amount: amount, left: left));

MyWallet walletFixture({int balance = 150000}) =>
    MyWallet.fromJson(myWalletJson(balance: balance));
