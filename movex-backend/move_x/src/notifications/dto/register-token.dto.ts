import { IsString, IsNotEmpty, IsOptional, IsEnum } from 'class-validator';

export enum PlatformType {
  ANDROID = 'android',
  IOS = 'ios',
  WEB = 'web',
}

export class RegisterTokenDto {
  @IsString()
  @IsNotEmpty()
  token: string;

  @IsEnum(PlatformType)
  @IsNotEmpty()
  platform: PlatformType;

  @IsString()
  @IsOptional()
  deviceInfo?: string;
}
