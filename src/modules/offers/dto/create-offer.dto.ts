import {
  IsNotEmpty,
  IsString,
  IsNumber,
  IsOptional,
  IsUUID,
  IsBoolean,
} from 'class-validator';

export class CreateOfferDto {
  @IsOptional()
  @IsUUID()
  requestId?: string;

  @IsNotEmpty()
  @IsNumber()
  price: number;

  @IsNotEmpty()
  @IsString()
  condition: string;

  @IsNotEmpty()
  @IsString()
  deliveryTime: string;

  @IsOptional()
  @IsString()
  notes?: string;

  // Filled from the request when a store leaves it empty.
  @IsOptional()
  @IsString()
  description?: string;

  @IsNotEmpty()
  @IsString()
  city: string;

  @IsNotEmpty()
  @IsString()
  region: string;

  @IsOptional()
  @IsNumber()
  quantity?: number;

  @IsOptional()
  inStore?: boolean;

  @IsOptional()
  @IsString()
  imageUrl?: string;

  @IsOptional()
  @IsBoolean()
  deliveryAvailable?: boolean;

  @IsOptional()
  @IsBoolean()
  exchangeAvailable?: boolean;

  @IsOptional()
  @IsString()
  vehicleBrand?: string;

  @IsOptional()
  @IsString()
  vehicleModel?: string;

  @IsOptional()
  @IsString()
  vehicleYear?: string;

  @IsOptional()
  @IsString()
  vehicleEngine?: string;

  @IsOptional()
  @IsString()
  fuelType?: string;

  @IsOptional()
  @IsString()
  category?: string;

  @IsOptional()
  @IsString()
  vehicleType?: string;

  @IsOptional()
  @IsString()
  manufactureCountry?: string;

  @IsOptional()
  @IsString()
  brandOriginCountry?: string;

  @IsOptional()
  @IsString()
  phoneNumber?: string;

  // Agent (staff) only: offer on behalf of this store.
  @IsOptional()
  @IsUUID()
  supplierId?: string;
}
