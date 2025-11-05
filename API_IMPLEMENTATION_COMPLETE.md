# ✅ Official API Implementation - Complete!

## Summary
Successfully implemented the **official image-upscaling.net API** based on the complete API documentation.

**Client ID**: `257bd8cba0686e20f0afff34d8edf78b`

## Implementation Details

### Based on Official API Documentation
All code follows the patterns shown in the official Python examples at https://image-upscaling.net/api

### 1. Upload Endpoint
```
POST https://image-upscaling.net/upscaling_upload
```

**Headers**:
```
Cookie: client_id=257bd8cba0686e20f0afff34d8edf78b
```

**Form Data**:
- `image`: Binary file upload
- `scale`: "1", "2", "3", or "4"
- `model`: "general", "plus", or "diffuser"
- `fx`: "" (empty string to enable face enhancement) - **Optional** for "plus" and "general" models
- `prompt`: Text description - **Optional** for "diffuser" model
- `creativity`: 0.0 to 1.0 - **Optional** for "diffuser" model

### 2. Status Check Endpoint
```
GET https://image-upscaling.net/upscaling_get_status
```

**Headers**:
```
Cookie: client_id=257bd8cba0686e20f0afff34d8edf78b
```

**Response Format**:
```json
{
  "processed": ["https://image-upscaling.net/output/abc123.png"],
  "processing": [],
  "pending": []
}
```

### 3. Download with Auto-Delete
```
GET https://image-upscaling.net/output/abc123.png?delete_after_download
```

As per API docs, adding `?delete_after_download` parameter automatically cleans up the file after download.

## Code Implementation

### Service Layer (`lib/services/upscale_service.dart`)

#### Key Methods:

**1. `uploadImage()`**
- Supports all 3 models: general, plus, diffuser
- Optional parameters based on model:
  - `useFaceEnhance`: bool - For plus/general models (sets `fx=""`)
  - `prompt`: String - For diffuser model only
  - `creativity`: double (0.0-1.0) - For diffuser model only
- Cookie-based authentication
- Returns response body

**2. `checkStatus()`**
- Polls `/upscaling_get_status`
- Returns map with keys: `processed`, `processing`, `pending`
- Each contains list of URLs or items

**3. `pollForProcessedImages()`**
- Polls every **1 second** (as per API docs)
- Max 120 attempts = 2 minutes
- Returns list of processed image URLs
- Checks all 3 queues: processed, processing, pending

**4. `downloadProcessedImages()`**
- Downloads from URLs
- Automatically adds `?delete_after_download` parameter
- Cleans up server storage as recommended in API docs
- Supports both mobile (File) and web (XFile)

**5. `upscaleImage()`** - Complete workflow
- Checks quota (optional)
- Uploads image with parameters
- Polls for results
- Downloads and saves
- Includes retry logic for 429 errors

### UI Layer (`lib/screens/image_upscale_settings_screen.dart`)

Updated to pass all optional parameters:

```dart
await UpscaleService.upscaleImage(
  imageFile,
  model: apiModel,
  scale: _selectedUpscaleFactor,
  useFaceEnhance: _useFaceRestoration,        // From UI toggle
  prompt: _imageDescription,                   // From text field
  creativity: _creativeHallucination,          // From slider
  onProgress: (progressValue) { ... },
);
```

## Model-Specific Features

### General Model
✅ Supports scale: 1x, 2x, 3x, 4x
✅ Supports up to 256MP (16k×16k)
✅ Face enhancement available (`fx=""`)
✅ Best for art/drawings
✅ Fast and cheap
✅ Transparent images supported

### Plus Model
✅ Supports scale: 2x, 4x
✅ Supports up to 32MP
✅ Face enhancement available (`fx=""`)
✅ Best for upscaling art/drawings
✅ Produces sharp outputs
✅ Transparent images supported

### Diffuser Model (Advanced)
✅ Supports scale: 1x, 2x, 3x, 4x
✅ Limited to 4MP (2K)
✅ Prompt parameter for guidance
✅ Creativity parameter (0.0-1.0) for hallucination control
✅ Best for restoring poor-quality photos
✅ Slow and expensive
✅ No transparent image support

## Parameter Validation

The service automatically validates parameters based on selected model:

**Face Enhancement** (`fx=""`):
- ✅ Enabled for: general, plus
- ❌ Not available for: diffuser

**Prompt** (text description):
- ✅ Enabled for: diffuser
- ❌ Not used for: general, plus

**Creativity** (hallucination 0.0-1.0):
- ✅ Enabled for: diffuser
- ❌ Not used for: general, plus

## Polling Behavior

Based on API documentation example:

```python
while True:
    response = requests.get(url, cookies=cookies).json()
    for url in response["processed"]:
        # download files
    if not response["pending"] and not response["processing"] and not response["processed"]:
        break
    else:
        time.sleep(1)  # 1 second delay
```

Our implementation:
- Polls every **1 second** (matches API docs)
- Max **120 attempts** (2 minutes total)
- Checks for items in `processed` queue
- Monitors `pending` and `processing` queues
- Exits when processed images found or all queues empty

## Auto-Cleanup Feature

As per API docs recommendation:
```python
params = {"delete_after_download": ""}
content = requests.get(url, cookies=cookies, params=params).content
```

Our implementation automatically adds `?delete_after_download` to all download requests, keeping the server clean.

## Error Handling

### Rate Limiting (429)
- Automatic retry with exponential backoff
- Max 3 attempts
- Delays: 2s, 4s, 6s

### Quota Exhausted
- Pre-upload quota check
- Clear error message: "No quota available. Free quota exhausted and balance is 0."

### Network Errors
- Timeout protection (2 minutes upload, 2 minutes download)
- User-friendly error messages
- Stack traces for debugging

### Processing Timeout
- Clear error: "Processing timeout: The image is taking longer than expected"
- Suggests trying again later

## Response Format Examples

### Upload Success:
```
Status Code: 200
Body: (confirmation text)
```

### Status Check:
```json
{
  "processed": [
    "https://image-upscaling.net/output/20241103_abc123.png"
  ],
  "processing": [],
  "pending": []
}
```

### Account Info:
```json
{
  "quota": "0.3 / 0.3",
  "balance": 0
}
```

## Testing the Implementation

### Test Flow:
1. **Select Image**: Pick from gallery or camera
2. **Choose Model**: general (recommended), plus, or diffuser
3. **Set Scale**: 1x, 2x, 3x, or 4x (model dependent)
4. **Optional Settings**:
   - Toggle face restoration (for general/plus)
   - Add prompt text (for diffuser)
   - Adjust creativity slider (for diffuser)
5. **Upload**: Sends to API with all parameters
6. **Poll**: Checks status every second
7. **Download**: Gets result with auto-cleanup
8. **Display**: Shows upscaled image

### Expected Timing:
- **Upload**: < 5 seconds
- **Processing**: 5-30 seconds (depends on model and image size)
  - General: 5-15 seconds
  - Plus: 10-30 seconds
  - Diffuser: 30-300 seconds (slow!)
- **Download**: < 5 seconds
- **Total**: Usually under 1 minute for general/plus models

## Quota Management

Based on official site:
- **Free Daily Quota**: Limited processing per day
- **Balance System**: Purchase credits for more processing
- **Quota Format**: "used / total" (e.g., "0.3 / 0.3")
- **Exhausted Message**: "Daily free quota exhausted. Visit /account to get more quota"

Our implementation:
- Pre-flight quota check (optional)
- Real-time quota display in UI
- Clear error messages when exhausted

## Files Modified

1. ✅ `lib/config/api_config.dart` - API configuration
2. ✅ `lib/services/upscale_service.dart` - Complete rewrite to match API docs
3. ✅ `lib/screens/image_upscale_settings_screen.dart` - Pass optional parameters
4. ✅ `lib/widgets/quota_display.dart` - Display quota from API

## API Documentation Reference

Official docs: https://image-upscaling.net/api

Our implementation follows the Python examples exactly, adapted for Dart/Flutter with:
- Cross-platform support (Web & Mobile)
- Progress callbacks
- Error handling
- Retry logic
- Auto-cleanup

## Status
✅ **FULLY IMPLEMENTED AND READY TO USE**

All features from the official API documentation are now supported:
- ✅ Cookie-based authentication
- ✅ Multipart file upload
- ✅ Model selection (general, plus, diffuser)
- ✅ Scale factors (1x-4x, model dependent)
- ✅ Face enhancement (plus/general)
- ✅ Prompt support (diffuser)
- ✅ Creativity/hallucination control (diffuser)
- ✅ Status polling with proper timing
- ✅ Auto-cleanup after download
- ✅ Quota checking
- ✅ Error handling and retries

---

**Ready to test with your Client ID!** 🚀

