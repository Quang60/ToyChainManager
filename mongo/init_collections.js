// init_collections.js : tạo database toy_content với 4 collection + JSON Schema validation (Bảng 4 giữa kỳ).
// Chạy bằng mongosh (xem scripts/init_all). Chạy lại được: collection đã có thì cập nhật validator.

const d = db.getSiblingDB('toy_content');
const STORES = ['DONG', 'TAY', 'NAM', 'BAC'];

function ensureCollection(name, schema) {
  const opts = { validator: { $jsonSchema: schema }, validationLevel: 'strict', validationAction: 'error' };
  if (d.getCollectionNames().includes(name)) {
    d.runCommand(Object.assign({ collMod: name }, opts));
    print('[mongo] cập nhật validator: ' + name);
  } else {
    d.createCollection(name, opts);
    print('[mongo] tạo collection: ' + name);
  }
}

ensureCollection('product_details', {
  bsonType: 'object',
  required: ['productId', 'productName', 'toyType', 'specifications', 'updatedAt'],
  properties: {
    productId:      { bsonType: 'string', description: 'khớp product.product_id ở PostgreSQL (SP001..)' },
    productName:    { bsonType: 'string' },
    toyType:        { bsonType: 'string' },
    description:    { bsonType: 'string' },
    specifications: {
      bsonType: 'object',
      properties: {
        minAge:     { bsonType: ['int', 'long'], minimum: 0 },
        pieceCount: { bsonType: ['int', 'long'], minimum: 0 },
        material:   { bsonType: 'string' }
      }
    },
    tags:           { bsonType: 'array', items: { bsonType: 'string' } },
    updatedAt:      { bsonType: 'date' }
  }
});

ensureCollection('product_reviews', {
  bsonType: 'object',
  required: ['reviewId', 'productId', 'storeId', 'rating', 'createdAt'],
  properties: {
    reviewId:  { bsonType: 'string' },
    productId: { bsonType: 'string' },
    storeId:   { enum: STORES },
    rating:    { bsonType: ['int', 'long'], minimum: 1, maximum: 5 },
    content:   { bsonType: 'string' },
    mediaIds:  { bsonType: 'array', items: { bsonType: 'string' } },
    createdAt: { bsonType: 'date' }
  }
});

ensureCollection('store_events', {
  bsonType: 'object',
  required: ['eventId', 'storeId', 'eventType', 'ts'],
  properties: {
    eventId:   { bsonType: 'string' },
    storeId:   { enum: STORES },
    eventType: { bsonType: 'string' },
    ts:        { bsonType: 'date' },
    payload:   { bsonType: 'object' }
  }
});

ensureCollection('product_media', {
  bsonType: 'object',
  required: ['mediaId', 'productId', 'fileId', 'mimeType', 'mediaType'],
  properties: {
    mediaId:   { bsonType: 'string' },
    productId: { bsonType: 'string' },
    fileId:    { bsonType: 'objectId', description: '_id của file trong GridFS (fs.files)' },
    mimeType:  { bsonType: 'string' },
    mediaType: { enum: ['image', 'video'] },
    filename:  { bsonType: 'string' }
  }
});

// ---- Tự kiểm tra validation ----
function mustReject(label, coll, doc) {
  try {
    d.getCollection(coll).insertOne(doc);
    print('[mongo] FAIL: ' + label + ' đã được chấp nhận (đáng lẽ phải bị từ chối)');
    d.getCollection(coll).deleteOne({ _id: doc._id });
    quit(1);
  } catch (e) {
    print('[mongo] PASS: ' + label + ' bị từ chối');
  }
}

mustReject('review có rating = 9', 'product_reviews',
  { _id: 'validation-test-1', reviewId: 'TEST', productId: 'SP001', storeId: 'DONG', rating: 9, createdAt: new Date() });
mustReject('review thiếu productId', 'product_reviews',
  { _id: 'validation-test-2', reviewId: 'TEST', storeId: 'DONG', rating: 5, createdAt: new Date() });

// document đúng mẫu SP001 (mục 4.2 giữa kỳ) phải được chấp nhận
try {
  d.product_details.insertOne({
    _id: 'validation-test-ok',
    productId: 'SP001', productName: 'LEGO City', toyType: 'building_blocks',
    description: 'Bộ đồ chơi lắp ráp thành phố',
    specifications: { minAge: 6, pieceCount: 450, material: 'ABS' },
    tags: ['lắp ráp', 'thành phố'], updatedAt: new Date()
  });
  d.product_details.deleteOne({ _id: 'validation-test-ok' });
  print('[mongo] PASS: document mẫu SP001 được chấp nhận');
} catch (e) {
  print('[mongo] FAIL: document mẫu SP001 bị từ chối: ' + e);
  quit(1);
}
