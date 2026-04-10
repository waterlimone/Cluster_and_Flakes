process hello {
    output:
    stdout emit: greeting

    script:
    """
    echo 'Hello from the Nix container!'
    """
}

process merge_step {
    cpus 6
    container 'merge:v1.00'

    input:
    path maf_folder
    output:
    path 'merged_mafs.parquet', emit: merged_parquet
    stdout emit: mergeOut

    script:
    """
    python /bin/remove_non_general.py -i ./mafs -o ./
    """
}

process deduplicate_step {
    cpus 6
    container 'deduplicate:v1.00'

    input:
    path merged_parquet
    output:
    // path 
    stdout emit: deduplicateOut

    script:
    """
    python /bin/deduplicate.py -i ./merged_mafs.parquet -o ./
    """
}

workflow {
    hello()
    hello.out.greeting.view { greeting -> "Container says: $greeting" }

    maf_path = channel.fromPath('/run/media/cam/MushiVille/Projects/mafExample/mafs')
    merge_step(maf_path)
    deduplicate_step(merge_step.out.merged_parquet)
}