export class CreateEmpresaDto {
  email: string;
  password: string;
  nombreEmpresa: string;
  razonSocial: string;
  nit: string;
  fechaMatricula: string; // ISO date string
  direccion: string;
  celular: string;
  tipoSociedad: string;
  nombreRepresentanteLegal: string;
  cedulaRepresentanteLegal: string;
}
