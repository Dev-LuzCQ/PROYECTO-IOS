import SwiftUI

struct PoliticasView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Title
                Text("TÉRMINOS Y CONDICIONES DE USO")
                    .font(.system(size: 18, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 16)

                // Section 1: Aceptación de los Términos
                PolicySection(
                    number: "1",
                    title: "Aceptación de los Términos",
                    content: """
                    Al acceder, descargar, instalar y/o utilizar la aplicación móvil ("la App") desarrollada por [Nombre de la Empresa], el usuario ("Usuario") acepta quedar sujeto a los presentes Términos y Condiciones de Uso. En caso de no estar de acuerdo, deberá abstenerse de usar la App.
                    """
                )

                // Section 2: Objeto de la App
                PolicySection(
                    number: "2",
                    title: "Objeto de la App",
                    content: """
                    La App tiene como finalidad ofrecer una plataforma de comercio electrónico (e-commerce) a través de la cual los Usuarios pueden adquirir productos y/o servicios de distintos proveedores y directamente de [Nombre de la Empresa], realizar pagos electrónicos, hacer seguimiento de sus pedidos y acceder a promociones y beneficios.
                    """
                )

                // Section 3: Capacidad legal
                PolicySection(
                    number: "3",
                    title: "Capacidad legal",
                    content: """
                    El uso de la App está permitido únicamente a personas mayores de edad conforme a la legislación aplicable en su país de residencia. El Usuario declara y garantiza que cuenta con la capacidad legal necesaria para contratar y obligarse de acuerdo con estos Términos.
                    """
                )

                // Section 4: Registro y cuenta de Usuario
                PolicySection(
                    number: "4",
                    title: "Registro y cuenta de Usuario",
                    content: """
                    Para acceder a ciertas funcionalidades es necesario crear una cuenta proporcionando datos verídicos, completos y actualizados.

                    • El Usuario es responsable de mantener la confidencialidad de sus credenciales de acceso y de todos los actividades realizadas en su cuenta.

                    • [Nombre de la Empresa] se reserva el derecho de suspender o cancelar cuentas en caso de detectar uso fraudulento, incumplimiento de los presentes Términos o uso indebido de la App.
                    """
                )

                // Section 5: Productos y servicios ofrecidos
                PolicySection(
                    number: "5",
                    title: "Productos y servicios ofrecidos",
                    content: """
                    • La información sobre productos (descripciones, precios, imágenes, disponibilidad, etc.) es proporcionada por los proveedores y/o por [Nombre de la Empresa].

                    • Los precios podrán estar sujetos a cambios sin previo aviso.

                    • En caso de error tipográfico o técnico en los precios o características, [Nombre de la Empresa] se reserva el derecho de cancelar o modificar la orden, notificando oportunamente al Usuario.
                    """
                )

                // Section 6: Proceso de compra
                PolicySection(
                    number: "6",
                    title: "Proceso de compra",
                    content: """
                    • Para concretar una compra, el Usuario deberá seleccionar los productos, añadirlos al carrito y completar el proceso de pago en la pasarela disponible.

                    • Una vez realizada la transacción, se enviará al Usuario una confirmación electrónica (recibo/factura).

                    • El contrato de compraventa se entenderá perfeccionado cuando [Nombre de la Empresa] confirme la aceptación del pedido.
                    """
                )

                // Section 7: Pagos
                PolicySection(
                    number: "7",
                    title: "Pagos",
                    content: """
                    Los pagos se realizan mediante métodos electrónicos disponibles en la App (tarjeta de crédito, débito, billeteras digitales, transferencias, etc.).

                    Todos los pagos son procesados de forma segura por terceros especializados en procesamiento de pagos.

                    [Nombre de la Empresa] no almacena información financiera sensible como números de tarjeta.
                    """
                )

                // Section 8: Envíos y entregas
                PolicySection(
                    number: "8",
                    title: "Envíos y entregas",
                    content: """
                    • Los tiempos de entrega al Usuario al momento de realizar la compra y pueden variar según la ubicación y disponibilidad de stock.

                    • Los costos de envío se calcularán y mostrarán antes de confirmar el pedido.

                    • [Nombre de la Empresa] no será responsable por retrasos causados por terceros (transportistas, aduanas, fenómenos de fuerza mayor).
                    """
                )

                // Section 9: Devoluciones, cambios y reembolsos
                PolicySection(
                    number: "9",
                    title: "Devoluciones, cambios y reembolsos",
                    content: """
                    • El Usuario tiene derecho a solicitar la devolución o cambio de un producto conforme a la política de devoluciones publicada en la App.

                    • El producto debe estar en condiciones originales, sin uso y con su empaque intacto.

                    • En caso de reembolso, este se procesará mediante el mismo método de pago utilizado en la compra, en un plazo razonable.
                    """
                )

                // Section 10: Derechos de propiedad intelectual
                PolicySection(
                    number: "10",
                    title: "Derechos de propiedad intelectual",
                    content: """
                    • Todos los derechos de autor, marcas, patentes, diseños, interfaces gráficas, software, bases de datos y demás elementos de la App son propiedad exclusiva de [Nombre de la Empresa] o de sus licenciantes.

                    • Está prohibida su reproducción, distribución, modificación, ingeniería inversa o uso no autorizado sin el consentimiento expreso y por escrito.
                    """
                )

                // Section 11: Uso prohibido
                PolicySection(
                    number: "11",
                    title: "Uso prohibido",
                    content: """
                    El Usuario se compromete a no utilizar la App para:

                    • Realizar actividades ilícitas, fraudulentas o contrarias a la moral.

                    • Publicar o transmitir contenido ofensivo, difamatorio o que vulnere derechos de terceros.

                    • Afectar el funcionamiento de la App, intentar acceder a sistemas restringidos o introducir malware.
                    """
                )

                // Section 12: Responsabilidad
                PolicySection(
                    number: "12",
                    title: "Responsabilidad",
                    content: """
                    • La App se proporciona "tal cual" y "según disponibilidad". No se garantiza un funcionamiento ininterrumpido o libre de errores.

                    • [Nombre de la Empresa] no será responsable por pérdidas indirectas, lucro cesante, daños emergentes o perjuicios derivados del uso de la App.

                    • La responsabilidad máxima de [Nombre de la Empresa] se limita al monto efectivamente pagado por el Usuario en la transacción correspondiente.
                    """
                )

                // Section 13: Datos personales y privacidad
                PolicySection(
                    number: "13",
                    title: "Datos personales y privacidad",
                    content: """
                    El tratamiento de datos personales se rige por nuestra Política de Privacidad, la cual forma parte integral de los presentes Términos y está disponible dentro de la App.
                    """
                )

                // Section 14: Comunicaciones
                PolicySection(
                    number: "14",
                    title: "Comunicaciones",
                    content: """
                    El Usuario acepta recibir notificaciones electrónicas (correo, notificaciones push, SMS) relacionadas con su cuenta, órdenes y promociones, con la opción de darse de baja en cualquier momento.
                    """
                )

                // Section 15: Modificaciones
                PolicySection(
                    number: "15",
                    title: "Modificaciones",
                    content: """
                    [Nombre de la Empresa] podrá modificar los presentes Términos en cualquier momento. Las modificaciones entrarán en vigor desde su publicación en la App. El uso continuado de la App implica aceptación de dichas modificaciones.
                    """
                )

                // Section 16: Legislación aplicable y Jurisdicción
                PolicySection(
                    number: "16",
                    title: "Legislación aplicable y Jurisdicción",
                    content: """
                    Estos Términos se regirán por las leyes del país donde [Nombre de la Empresa] tenga su domicilio fiscal, y cualquier disputa se someterá a la jurisdicción de los tribunales competentes de dicho territorio.
                    """
                )

                // Privacy Policy Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("POLÍTICA DE PRIVACIDAD")
                        .font(.system(size: 18, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 16)

                    PrivacySection(
                        number: "1",
                        title: "Datos recopilados",
                        content: """
                        Recolectamos información que el Usuario proporciona (nombre, correo electrónico, dirección, teléfono, métodos de pago) y datos generados por el uso de la App (historial de compras, preferencias, ubicación aproximada, dispositivo, cookies).
                        """
                    )

                    PrivacySection(
                        number: "2",
                        title: "Finalidad del tratamiento",
                        content: """
                        • Procesar pedidos y pagos.
                        • Enviar confirmaciones y notificaciones de envío.
                        • Mejorar la experiencia del Usuario y personalizar ofertas.
                        • Cumplir obligaciones legales y fiscales.
                        """
                    )

                    PrivacySection(
                        number: "3",
                        title: "Transferencia de datos",
                        content: """
                        Podemos compartir datos con:
                        • Proveedores de servicios logísticos, de pago y tecnológicas.
                        • Autoridades cuando sea requerido legalmente.
                        • Nunca transferimos datos personales a terceros.
                        """
                    )

                    PrivacySection(
                        number: "4",
                        title: "Seguridad",
                        content: """
                        Implementamos medidas técnicas y organizativas razonables para proteger los datos contra acceso no autorizado, pérdida o destrucción.
                        """
                    )

                    PrivacySection(
                        number: "5",
                        title: "Derechos del Usuario",
                        content: """
                        El Usuario goza de los derechos de acceso, rectificación, cancelación y oposición (ARCO), así como portabilidad y limitación del tratamiento, a través de los canales provistos en la App.
                        """
                    )

                    PrivacySection(
                        number: "6",
                        title: "Conservación",
                        content: """
                        Los datos personales se conservarán únicamente durante el tiempo necesario para cumplir con la finalidad de su tratamiento y las obligaciones legales aplicables.
                        """
                    )
                }

                // Legal Warning
                VStack(alignment: .leading, spacing: 12) {
                    Text("AVISO LEGAL")
                        .font(.system(size: 16, weight: .bold))
                        .padding(.top, 16)

                    Text("""
                    • [Nombre de la Empresa] no garantiza que la App esté libre de interrupciones o errores.

                    • El Usuario es responsable exclusivo de la utilización de la App.

                    • Se recomienda revisar periódicamente la versión más reciente de estos Términos publicada en la App.
                    """)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Políticas y Aspectos legales")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            

            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // TODO: Handle share or print
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundColor(.primary)
                }
            }
        }
    }
}

// MARK: - Policy Section Component
struct PolicySection: View {
    let number: String
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(number). \(title)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)

            Text(content)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
    }
}

// MARK: - Privacy Section Component
struct PrivacySection: View {
    let number: String
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(number). \(title)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.primary)

            Text(content)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
    }
}

#Preview {
    NavigationStack {
        PoliticasView()
    }
}
