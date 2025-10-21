import SwiftUI

struct ProjectsScreen: View {
    @EnvironmentObject var coordinator: MainCoordinator
    @State private var searchText = ""
    @State private var loaderProgress: Float = 0.0
    @ObservedObject private var viewModel: ProjectsViewModel

    init(viewModel: ProjectsViewModel) {
        _viewModel = ObservedObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ZStack {
                List {
                    Section {
                        ForEach(filteredProjects) { project in
                            NavigationLink(value: project) {
                                ProjectRowView(project: project)
                            }
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Search Projects...")

                if viewModel.isLoading {
                    // Centered loader overlay while keeping navigation configuration stable
                    Loader(progress: $loaderProgress, animated: true)
                        .frame(width: 64, height: 64)
                }
            }
            .disabled(viewModel.isLoading)
            .navigationTitle("Projects")
            .navigationDestination(for: Project.self) { project in
                ProjectDetailScreen(project: project)
            }
            .navigationDestination(for: WorkItem.self) { item in
                WorkItemDetailView(item: item)
            }
        }
        .task { await viewModel.loadProjects() }
    }

    var filteredProjects: [Project] {
        if searchText.isEmpty {
            return viewModel.projects
        } else {
            return viewModel.projects.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
}
