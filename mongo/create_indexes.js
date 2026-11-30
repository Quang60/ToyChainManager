// create_indexes.js : chỉ mục MongoDB theo Bảng 5.2 giữa kỳ. Chạy lại được.
// CHƯA tạo TTL trên store_events.ts vì chưa chốt chính sách lưu dữ liệu.

const d = db.getSiblingDB('toy_content');

d.product_details.createIndex({ productId: 1 }, { unique: true, name: 'idx_product_id_unique' });
d.product_details.createIndex({ tags: 1 }, { name: 'idx_tags' });
// default_language 'none': tiếng Việt không có stemmer, tránh xử lý ngôn ngữ sai
d.product_details.createIndex({ productName: 'text', description: 'text' },
                              { name: 'idx_text_name_desc', default_language: 'none' });

d.product_reviews.createIndex({ productId: 1, createdAt: -1 }, { name: 'idx_reviews_product_created' });
d.product_reviews.createIndex({ productId: 1, rating: 1 }, { name: 'idx_reviews_product_rating' });

d.product_media.createIndex({ productId: 1, mediaType: 1 }, { name: 'idx_media_product_type' });

d.store_events.createIndex({ storeId: 1, ts: 1 }, { name: 'idx_events_store_ts' });

print('[mongo] đã tạo chỉ mục');

// ---- Tự kiểm tra ----
let failed = false;

// 1) "20 đánh giá mới nhất của SP001" phải dùng IXSCAN và chỉ đọc xấp xỉ số bản ghi trả về
const ex = d.product_reviews.find({ productId: 'SP001' }).sort({ createdAt: -1 }).limit(20)
            .explain('executionStats');
const usesIndex = JSON.stringify(ex.queryPlanner.winningPlan).includes('IXSCAN');
const examined = ex.executionStats.totalDocsExamined;
const returned = ex.executionStats.nReturned;
print('[mongo] explain reviews SP001: IXSCAN=' + usesIndex + ', nReturned=' + returned +
      ', totalDocsExamined=' + examined);
if (!usesIndex || examined > returned + 5) { print('[mongo] FAIL: truy vấn đánh giá không tận dụng chỉ mục'); failed = true; }
else { print('[mongo] PASS: truy vấn đánh giá dùng IXSCAN'); }

// 2) không có chỉ mục TTL
const ttl = [];
['product_details', 'product_reviews', 'product_media', 'store_events'].forEach(function (c) {
  d.getCollection(c).getIndexes().forEach(function (i) { if (i.expireAfterSeconds !== undefined) ttl.push(c + '.' + i.name); });
});
if (ttl.length > 0) { print('[mongo] FAIL: có chỉ mục TTL: ' + ttl.join(', ')); failed = true; }
else { print('[mongo] PASS: không có chỉ mục TTL'); }

if (failed) { quit(1); }
