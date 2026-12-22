import {
  Controller,
  Post,
  UseGuards,
  UseInterceptors,
  UploadedFile,
  BadRequestException,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { FileInterceptor } from '@nestjs/platform-express';
import { CloudinaryService, ALLOWED_UPLOAD_MIME_TYPES } from './cloudinary.service';

@Controller('upload')
@UseGuards(AuthGuard('jwt'))
export class CloudinaryController {
  constructor(private readonly cloudinaryService: CloudinaryService) {}

  @Post()
  @UseInterceptors(
    FileInterceptor('file', {
      limits: { fileSize: 10 * 1024 * 1024 },
      fileFilter: (_req, file, cb) => {
        if (ALLOWED_UPLOAD_MIME_TYPES.has(file.mimetype)) {
          cb(null, true);
        } else {
          cb(new BadRequestException('Unsupported file type. Allowed: JPEG, PNG, WebP, GIF, HEIC, PDF.'), false);
        }
      },
    }),
  )
  async uploadImage(@UploadedFile() file: Express.Multer.File) {
    if (!file) {
      throw new BadRequestException('File is required');
    }
    try {
      const result = await this.cloudinaryService.uploadFile(file);
      return {
        url: result.secure_url,
        publicId: result.public_id,
        bytes: result.bytes,
        format: result.format,
      };
    } catch (error) {
      console.warn('Cloudinary upload failed/unconfigured, using local file storage fallback:', error?.message || error);
      const localUrl = await this.cloudinaryService.saveFileLocally(file);
      return {
        url: localUrl,
        publicId: 'local',
        bytes: file.size,
        format: file.mimetype ? file.mimetype.split('/')[1] : 'jpg',
      };
    }
  }
}
