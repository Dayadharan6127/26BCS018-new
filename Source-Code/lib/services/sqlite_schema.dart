// SQLite database schema, foreign-key relationships, and versioned migrations
// for SpareSwap. Designed to run with `PRAGMA foreign_keys = ON;` via `sqflite`
// on Android/mobile while keeping the shared JSON schema compatible with Web.

class SqliteSchema {
  static const int version = 1;
  static const String databaseName = 'spareswap.db';

  /// Must be executed on every database open (`onConfigure`) to enforce FK integrity.
  static const String enableForeignKeys = 'PRAGMA foreign_keys = ON;';

  static const List<String> createTablesV1 = [
    '''
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      display_alias TEXT NOT NULL,
      approx_area TEXT NOT NULL,
      rating REAL NOT NULL CHECK (rating >= 0 AND rating <= 5),
      review_count INTEGER NOT NULL DEFAULT 0 CHECK (review_count >= 0),
      is_demo_user INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL
    );
    ''',
    '''
    CREATE TABLE IF NOT EXISTS vehicles (
      id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      type TEXT NOT NULL CHECK (type IN ('car', 'bike')),
      make TEXT NOT NULL,
      model TEXT NOT NULL,
      year INTEGER NOT NULL,
      variant TEXT NOT NULL DEFAULT '',
      FOREIGN KEY (owner_id) REFERENCES users (id) ON DELETE CASCADE
    );
    ''',
    '''
    CREATE TABLE IF NOT EXISTS listings (
      id TEXT PRIMARY KEY,
      seller_id TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      vehicle_type TEXT NOT NULL CHECK (vehicle_type IN ('car', 'bike')),
      category TEXT NOT NULL,
      condition TEXT NOT NULL,
      part_number TEXT NOT NULL DEFAULT '',
      price_inr INTEGER NOT NULL CHECK (price_inr > 0),
      approx_area TEXT NOT NULL,
      approx_distance_km REAL NOT NULL DEFAULT 0,
      availability TEXT NOT NULL DEFAULT 'Available',
      is_draft INTEGER NOT NULL DEFAULT 0,
      is_demo_data INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL,
      FOREIGN KEY (seller_id) REFERENCES users (id) ON DELETE CASCADE
    );
    ''',
    '''
    CREATE TABLE IF NOT EXISTS vehicle_fitment (
      id TEXT PRIMARY KEY,
      listing_id TEXT NOT NULL,
      vehicle_make TEXT NOT NULL,
      vehicle_model TEXT NOT NULL,
      year_from INTEGER NOT NULL,
      year_to INTEGER NOT NULL CHECK (year_to >= year_from),
      notes TEXT NOT NULL DEFAULT '',
      FOREIGN KEY (listing_id) REFERENCES listings (id) ON DELETE CASCADE
    );
    ''',
    '''
    CREATE TABLE IF NOT EXISTS photos (
      id TEXT PRIMARY KEY,
      listing_id TEXT NOT NULL,
      uri TEXT NOT NULL,
      caption TEXT NOT NULL DEFAULT '',
      sort_order INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (listing_id) REFERENCES listings (id) ON DELETE CASCADE
    );
    ''',
    '''
    CREATE TABLE IF NOT EXISTS pickup_requests (
      id TEXT PRIMARY KEY,
      listing_id TEXT NOT NULL,
      buyer_id TEXT NOT NULL,
      seller_id TEXT NOT NULL,
      offered_price_inr INTEGER NOT NULL CHECK (offered_price_inr > 0),
      preferred_window TEXT NOT NULL,
      note TEXT NOT NULL DEFAULT '',
      status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'declined', 'cancelled', 'completed')),
      safe_meetup_zone TEXT NOT NULL,
      relay_code TEXT NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY (listing_id) REFERENCES listings (id) ON DELETE CASCADE,
      FOREIGN KEY (buyer_id) REFERENCES users (id) ON DELETE CASCADE,
      FOREIGN KEY (seller_id) REFERENCES users (id) ON DELETE CASCADE
    );
    ''',
    '''
    CREATE TABLE IF NOT EXISTS reviews (
      id TEXT PRIMARY KEY,
      seller_id TEXT NOT NULL,
      reviewer_id TEXT NOT NULL,
      rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
      comment TEXT NOT NULL,
      is_demo_data INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL,
      FOREIGN KEY (seller_id) REFERENCES users (id) ON DELETE CASCADE,
      FOREIGN KEY (reviewer_id) REFERENCES users (id) ON DELETE CASCADE
    );
    ''',
  ];

  /// Versioned migration registry for safe schema upgrades.
  static const Map<int, List<String>> migrations = {
    1: createTablesV1,
  };

  /// Query to verify no orphaned child records exist after writes or migrations.
  static const String foreignKeyCheck = 'PRAGMA foreign_key_check;';
}
