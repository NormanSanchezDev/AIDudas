import Foundation
import Testing
@testable import AIDudas

@MainActor
struct VisionProbe {
    @Test func routing() async {
        let cases: [(ExpertKind, String)] = [
            (.marketing, "¿Cómo consigo mis primeros 1000 usuarios?"),
            (.marketing, "Planea una campaña de lanzamiento en redes sociales"),
            (.marketing, "Escribe un documento con un plan de lanzamiento para mi app"),
            (.design, "Crea un icono de un cohete azul"),
            (.design, "¿Qué paleta de colores uso para una app de meditación?"),
            (.design, "Mejora la experiencia de usuario de mi pantalla de registro"),
            (.business, "¿Cuánto debería cobrar por mi suscripción?"),
            (.business, "Haz un modelo de negocio para una app de recetas"),
            (.business, "¿Me conviene cobrar una sola vez o por mes?"),
            (.technical, "Crea una vista de login en SwiftUI"),
            (.technical, "¿Por qué mi app se cierra con un force unwrap?"),
            (.technical, "Genera el código de un botón animado en Kotlin"),
            (.qa, "Dame casos de prueba para el inicio de sesión"),
            (.qa, "Escribe pruebas unitarias para mi calculadora"),
            (.qa, "Redacta un reporte de bug: la app se cuelga al guardar"),
            (.copywriter, "Escribe un eslogan para mi app de finanzas"),
            (.copywriter, "Redacta la descripción para la App Store"),
            (.copywriter, "Corrige y mejora este texto: bienvenido a nuestra app muy buena")
,
            (.marketing, "Quiero que más gente descargue mi aplicación"),
            (.design, "Dibuja una ilustración de un zorro leyendo"),
            (.business, "Calcula los costos de mantener mi app un año"),
            (.technical, "¿Cómo guardo datos con SwiftData?"),
            (.qa, "¿Qué pruebas hago antes de publicar mi app?"),
            (.qa, "Encontré un error al rotar la pantalla, ayúdame a documentarlo"),
            (.copywriter, "Dame tres titulares para mi página web"),
            (.copywriter, "Escribe un correo de bienvenida para nuevos usuarios")
        ]
        let router = OrchestratorExpert()
        var hits = 0
        for (expected, prompt) in cases {
            do {
                let result = try await router.route(AgentRequest(prompt: prompt))
                let matches = result.expert == expected && result.isUnderstandable
                hits += matches ? 1 : 0
                print("PROBE|\(matches ? "ok" : "MISS")|\(expected)|\(result.expert)|\(result.isUnderstandable)|\(prompt)")
            } catch {
                print("PROBE|ERR|\(expected)|\(error)|\(prompt)")
            }
        }
        print("PROBE|total \(hits)/\(cases.count)")
    }

    @Test func pipeline() async {
        var history: [ConversationTurn] = []
        for prompt in [
            "Crea una vista de login en SwiftUI",
            "Crea un icono de un cohete azul",
            "Escribe un documento con un plan de lanzamiento para mi app",
            "Hola"
        ] {
            let start = Date()
            do {
                let response = try await GenerativeOrchestrator().generate(
                    AgentRequest(prompt: prompt, history: history)
                )
                history.append(ConversationTurn(prompt: prompt, answer: response.text))
                print("PROBE|\(Int(Date().timeIntervalSince(start)))s|\(response.expert)|artifacts \(response.artifacts.count)|complete \(String(describing: response.validation?.isComplete))|revised \(response.wasRevised)|\(response.validation?.feedback.prefix(100) ?? "")")
            } catch {
                print("PROBE|\(Int(Date().timeIntervalSince(start)))s|ERROR|\(error)")
            }
        }
    }
}
