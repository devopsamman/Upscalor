# ✅ Restored Original API: image-upscaling.net

## Summary
Successfully removed RapidAPI and restored the original **image-upscaling.net** API integration.

## API Details

### Endpoint
Based on [image-upscaling.net](https://image-upscaling.net) documentation:

- **Base URL**: `https://image-upscaling.net`
- **Upload**: `/upscaling_upload`
- **Status Check**: `/upscaling_get_status`
- **Account Info**: `/account`

### Authentication
Uses cookie-based authentication with client ID:
```
Cookie: client_id=257bd8cba0686e20f0afff34d8edf78b
```

### Request Format
```
POST https://image-upscaling.net/upscaling_upload
Headers:
  Cookie: client_id=257bd8cba0686e20f0afff34d8edf78b
Body: multipart/form-data
  - image: [binary file]
  - scale: "2" or "4"
  - model: "general", "plus", or "diffuser"
```

### Response Flow
1. **Upload** → Server accepts image and starts processing
2. **Poll Status** → Check `/upscaling_get_status` every 2 seconds
3. **Get URL** → Response contains `processed: ["https://..."]` with download URL
4. **Download** → Fetch the upscaled image from the URL

## Model Options

### General (Recommended for Most Use Cases)
- Supports up to 256MP (16k resolution)
- Best for art/drawings
- Fast and cheap
- Supports transparent images

### Plus
- Very good for decent quality images
- Supports up to 32MP
- Best for art/drawings
- Produces sharp outputs
- Supports transparent images

### Diffuser (Highest Quality, Slower)
- Excellent for restoring poor-quality photos
- Very good at upscaling small images
- Limited to 4MP (2K)
- Slow and expensive
- No transparent image support
- Supports creative hallucination parameter

## Features

According to the official site:
- ✅ Free daily quota
- ✅ Scale 2x or 4x
- ✅ Max file size: 25MB
- ✅ Max resolution: 5000×5000px (input), 16k×16k (output for General model)
- ✅ Supports PNG, JPG, WebP
- ✅ Face restoration option
- ✅ Creative hallucination control (for Diffuser)
- ✅ Bulk upscaling

## Files Changed

### 1. `lib/config/api_config.dart`
**Before** (RapidAPI):
```dart
static const String rapidApiKey = 'bcd13583a0msh1018de0b5ffd62ap1b83f4jsnebb064b02666';
static const String rapidApiHost = 'ai-image-upscaler1.p.rapidapi.com';
```

**After** (image-upscaling.net):
```dart
static const String baseUrl = 'https://image-upscaling.net';
static const String clientId = '257bd8cba0686e20f0afff34d8edf78b';
```

### 2. `lib/services/upscale_service.dart`
Complete rewrite to use the original API:
- ✅ Removed RapidAPI headers and authentication
- ✅ Restored cookie-based authentication
- ✅ Restored polling workflow (upload → poll → download)
- ✅ Added proper quota checking
- ✅ Supports all three models (general, plus, diffuser)

### 3. `lib/widgets/quota_display.dart`
- ✅ Removed RapidAPI-specific UI
- ✅ Restored original quota display format
- ✅ Shows free quota usage (e.g., "0.3 / 0.3")
- ✅ Shows balance if available

## How It Works Now

### Upload Flow:
1. User selects image
2. App uploads to `/upscaling_upload` with model and scale
3. Server responds with success (200)

### Processing Flow:
4. App polls `/upscaling_get_status` every 2 seconds
5. Server returns status with `processed` array when ready
6. Example response:
```json
{
  "processed": ["https://image-upscaling.net/output/abc123.png"]
}
```

### Download Flow:
7. App downloads image from URL
8. Saves to device storage
9. Shows result to user

## Quota System

Based on the official site:
- **Daily free quota**: Limited processing per day
- **Balance system**: Can purchase credits for more processing
- **Quota format**: "used / total" (e.g., "0.3 / 0.3")
- When exhausted: "Daily free quota exhausted. Visit /account to get more quota"

## Configuration

### Timeouts:
- **Upload**: 2 minutes
- **Download**: 2 minutes
- **Status check**: 30 seconds per check

### Polling:
- **Max attempts**: 60 (2 minutes total)
- **Delay**: 2 seconds between checks
- **Backoff**: First 5 attempts use 4s delay, then 2s

### Retry Logic:
- **Max retries**: 3 attempts
- **Delay**: 2, 4, 6 seconds (exponential backoff)
- **Rate limit**: Automatic retry on 429 errors

## Advantages Over RapidAPI

1. ✅ **Free daily quota** - No subscription needed for basic use
2. ✅ **Larger images** - Up to 256MP with General model
3. ✅ **More models** - 3 models vs 1 (General, Plus, Diffuser)
4. ✅ **Better quality** - Specialized models for different use cases
5. ✅ **Transparent images** - Supported with General and Plus models
6. ✅ **Face restoration** - Built-in feature
7. ✅ **Creative control** - Hallucination parameter for Diffuser
8. ✅ **Open source friendly** - Free tier available

## Status
✅ **READY TO USE**

The app now uses the original image-upscaling.net API with all features:
- Cookie-based authentication
- Polling-based processing
- Quota checking
- Multiple model support
- Face restoration
- Error handling and retry logic

## Testing
Run the app and test:
```bash
flutter run
```

1. Select an image
2. Choose model (general recommended)
3. Choose scale (2x or 4x)
4. Enable face restoration if needed
5. Tap "Start Upscaling"
6. Wait for polling to complete (5-30 seconds typically)
7. View your upscaled image!

---

**Successfully restored to original API! 🎉**

